# Lambda Plan

**Team:** Team `13` (CoreFive)<br>
**Project name:** Khmer Word Mahjong<br>
**Team repository URL:** [thekingintheworld/worldtilepuzzle](https://github.com/thekingintheworld/worldtilepuzzle)<br>
**Lab session date:** [12/15/2026]<br>
**Members present:** [All members]<br>
**Report written by:** [Soeun Sereyvath]

## 1. Our app and where Lambda fits

Khmer Word Mahjong is a mobile game for learning Khmer: players match two tiles that join into a real Khmer word, and the words they find are saved to their vocabulary. Admins manage about 120 words and 12 levels on a website. Adding words one form at a time is slow, and a single typo in a Khmer word split breaks matching in the game. When an admin uploads a word list file, Lambda checks every word, saves the good ones to the database and writes a report, while the admin keeps working. The NestJS API still handles everything that needs an immediate answer, such as logging in and saving a player's stars.

![Proposed system architecture](../architecture/architecture.svg)

## 2. Event inventory

| # | When ___ happens (the event) | Event source (service and event type) | Function name | Then ___ (what the function does) | Result goes to | Now / Later |
|---|---|---|---|---|---|---|
| E1 | An admin uploads a word list (user story 2) | S3 `s3:ObjectCreated:*` under `imports/words/` | `teamX-import-words` | Check every word (piece 1 + piece 2 = word, no duplicates), clean the Khmer text and save the good words. | RDS `words` table and S3 `imports/reports/` | Now |
| E2 | Midnight in Cambodia (Daily Challenge) | EventBridge schedule, `cron(0 17 * * ? *)` (17:00 UTC = 00:00 UTC+7) | `teamX-reset-daily-challenge` | Close yesterday's Daily Challenge ranking and reset the streaks of players who missed a day. | RDS `daily` records | Later |
| E3 | Every 10 minutes (user story 4) | EventBridge schedule, `rate(10 minutes)` | `teamX-refresh-leaderboard` | Recalculate the top 50 players (stars, then score) and save the result. | RDS `leaderboard_cache` table | Later |
| E4 | A user registers with a phone number or email | API call from NestJS (asynchronous invoke) | `teamX-send-verification` | Send an OTP by SMS (SNS) or a verification email (SES). | The user's phone or inbox | Later (in our project's future plan) |
| E5 | A player finishes a level (user story 1) | API request | NestJS API | Save the stars, score and words. Keep the best result. | RDS progress records | Backend only, since the player needs an immediate answer |
| E6 | An admin edits one word or one level (user story 3) | API request | NestJS API | Save the change. | RDS `words` or `levels` | Backend only, since this is a standard update |

We chose E1 first because it runs independently of any user request, needs no outside provider (no SMS or email service) and is easy to test with small files. It also saves real work: our content owner has to enter about 120 words. Function names for E2, E3 and E4 are proposals.

## 3. The first function we will build

| Item | Our answer |
|---|---|
| Function name | `teamX-import-words` |
| User story it serves | As an admin, I want to upload a list of Khmer words at once so that I don't fill in 120 forms (user story 2). |
| Trigger | Bucket: `teamX-imports-<Account ID>` · Event type: `s3:ObjectCreated:*` · Prefix filter: `imports/words/` · Suffix filter: `.json` |
| What it reads from the event | For each entry in `event["Records"]`, read `s3.bucket.name`, `s3.object.key` and `s3.object.size` in bytes. Decode the key with `unquote_plus`. |
| What it does, step by step | 1. Reject files over 1 MiB or files that are not a JSON list. Nothing is saved.<br>2. For each word, remove invisible characters (zero-width spaces, `◌`) and normalize the text (Unicode NFC).<br>3. Check each word: all fields present, `part1 + part2 == word`, `part1` doesn't start with a dependent vowel sign or subscript (U+17B6–U+17D3), tier is 1–3, no duplicate word in the file.<br>4. Save the good words to RDS in one transaction. A word that already exists is updated, not added twice.<br>5. Write a report with the counts and the reason for each rejected word. |
| What it writes, and where | In RDS table `words`: insert or update `word, part1, part2, meaning, roman, tier`. In S3: `imports/reports/<file name>.report.json` with `saved`, `rejected` and a `problems` list. |
| Runtime | Python 3.13 with `pg8000` (a pure-Python PostgreSQL driver, easy to package). Handler: `lambda_function.lambda_handler`. |
| Execution role | `LabRole` for the lab. The function needs to read uploads, write reports, create network interfaces in the VPC and send logs to CloudWatch. |
| Network | Runs in the private subnets `teamX-data-a` and `teamX-data-b` with security group `teamX-lambda-sg`. `teamX-db-sg` allows PostgreSQL (port 5432) only from `teamX-api-sg` and `teamX-lambda-sg`. S3 is reached through the S3 gateway endpoint. |
| Memory and timeout | Start with 256 MB and 60 seconds to allow for the VPC connection, reading the file and saving about 120 words. Measure duration with a full 120-word file. |
| Concurrency | Reserved concurrency 2, so many uploads at once can't use up the database's connections. |
| What it writes to CloudWatch Logs | In `/aws/lambda/teamX-import-words`: `Imported imports/words/batch-1.json: saved=118 rejected=2` on success, `Rejected imports/words/notes.json: not a JSON list` for a bad file. |
| What happens if it fails | For a bad file or bad words, log the reason and write the report; good words are still saved. Let unexpected S3 or database errors propagate so Lambda retries. Saving uses insert-or-update in one transaction and the report key is fixed, so a retry gives the same result. Add a dead-letter queue for events that exhaust their retries. |

The [current Python draft](import-words/lambda_function.py) uses `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USERNAME`, `DB_PASSWORD` and an optional `MAX_BYTES` limit, the same names as our backend's `.env`. Package `pg8000` with the handler or put it in a Lambda layer. Later, the database password should move to AWS Secrets Manager.

It assumes the `words` table has a unique constraint on `word`. The table comes from the backend's words module migration (THOU THEARO's task, 28 Dec to 2 Jan).

### Loop check

**Does it write into the bucket that triggers it?** Yes.

**What stops its own output from starting it again?** The S3 trigger watches only objects created under `imports/words/` that end in `.json`. Reports go under `imports/reports/` and end in `.report.json`, so they never match the trigger. The function also skips any key that doesn't start with `imports/words/`.

## 4. Event flow

An admin uploads `words.json` to `imports/words/` (from the AWS console for now, later from the admin website with a presigned URL from the API). S3 invokes the function, which saves the good words to RDS and writes a report next to the uploads.

![Event flow for the first function. The admin uploads a word list to S3. Lambda checks it, saves the good words to RDS and writes a report under imports/reports/.](images/event-flow.svg)

## 5. Test plan

Use a new file name for each test except the replay. Clear the test words from the `words` table before the first test.

| # | What we do | What we expect to see |
|---|---|---|
| 1 | Upload a file with 3 correct words (សាលា, ប្រមូល, ភាសា) as `imports/words/test-1.json`. | 3 rows in `words`. `imports/reports/test-1.json.report.json` shows `saved: 3, rejected: 0`. CloudWatch shows `saved=3 rejected=0`. |
| 2 | Upload a report file directly as `imports/reports/test.json`. | No invocation for this key and no new report. |
| 3 | Upload a file where one word has a wrong split (ប្រ + មល for ប្រមូល) and two are correct. | The 2 correct words are saved. The report lists the wrong one: `"ប្រ" + "មល" does not make "ប្រមូល"`. |
| 4 | Upload a text file renamed `notes.json`. | CloudWatch shows `Rejected imports/words/notes.json: not a JSON list`. The report says the same. Nothing is saved. |
| 5 | Upload a 2 MiB file with the default limit. | The log and the report say `too large`. Nothing is saved. |
| 6 | Upload a word typed with a zero-width space (សា​លា) and a piece written as `◌ាប់`. | Both are cleaned and saved as `សាលា` and `ាប់`. |
| 7 | Upload `test-1.json` again (replay). | Still 3 rows, no duplicates. The report is overwritten with the same counts. |

## 6. Evidence

A Python draft exists and its checking logic was run locally. We have no verified AWS run or screenshots yet. We will add CloudWatch and S3 screenshots for tests 1 to 7 after the lab session.

## 7. Who did what

| Member | Proposed part of the work today |
|---|---|
| SOEUN SEREYVATH | Design the Lambda architecture and event flow, and the network path from Lambda to RDS and S3. |
| THOU THEARO | Implement the word checks and the database save, and prepare the test word files. |
| THOUNG SOKET | Check that the `words` table and unique constraint match the backend migration. |
| SOPHAL MENGCHHIV | Organize the six events by source, expected result and priority. |
| SOEURY SREYNO | Write the test steps and expected results, format the report and check that the diagrams and code link open. |

## 8. Questions

### Why use Lambda for word imports instead of the EC2 API servers?

An import checks and saves many words at once and isn't needed for an immediate answer. Running it in Lambda keeps the API servers free for players, and it costs nothing when no file is uploaded. The admin gets a report file instead of waiting on a page.

### Why did we mark the Daily Challenge reset (E2) as Later?

A file upload produces an S3 event, but midnight doesn't. We need an EventBridge schedule, and the Daily Challenge tables and rules in the backend must exist first. The game already builds the same daily board on every phone from the date, so the reset only matters for the ranking and streaks.

### What happens if fifty files are uploaded in the same minute?

Lambda could process them at the same time, but each run opens a database connection. With reserved concurrency set to 2, at most two imports run at once and the others wait, so the database isn't overloaded. Insert-or-update keeps the result correct when two files contain the same word. On EC2, we would have to build this queue ourselves.

### Assumptions and open questions

- We assume the `words` table has a unique constraint on `word` (backend migration).
- The 1 MiB limit is provisional; 120 words are about 20 KB.
- Should the admin website upload files directly with a presigned URL from the API, or should admins use the S3 console?
- How long should we keep uploaded files and reports?

## Before the leader sends

- [x] Confirm the team number, account ID, resource names, tags and handler path follow the naming rules.
- [x] Include at least four events from at least two user stories.
- [x] Complete section 3, including the loop check.
- [x] Check that every picture appears in the course website's Workspace tab.
- [x] Have another member review the `lambda-plan` pull request and merge it into `main`.
- [x] Delete lab resources and delete or correctly name any prototype function and bucket.
