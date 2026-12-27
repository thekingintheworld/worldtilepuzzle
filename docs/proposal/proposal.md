# Proposal and Architecture Design

- **Team:** Team 13 (CoreFive)
- **App name:** Khmer Word Mahjong (ល្បែងផ្គុំពាក្យខ្មែរ)
- **Team repository URL:** https://github.com/thekingintheworld/worldtilepuzzle
- **Report written by: Soeun Sereyvath & Soeury Sreyno** 
- **Date:** 23 December 2026

## 1. The problem and the users

Learning to read Khmer words is slow when it means repeating lists from a book, and learners lose interest quickly. Khmer Word Mahjong turns it into a game: a **player** taps two tiles that join into a real Khmer word (សា + លា = **សាលា**, school), and every matched word is saved to their vocabulary. Players can play as a **guest** without an account, or as a **user** (email or phone + password) whose stars and words are saved and who appears on the leaderboard. An **admin** manages the words and levels on a website.

The app needs cloud infrastructure because players use their own phones on mobile data, not the team's Wi-Fi, so the API must be reachable at any time from anywhere. Progress and the leaderboard must live in one shared database. Admins also need a way to add about 120 checked Khmer words at once.

## 2. Features

### Minimum features (we commit to these)

| # | User story | How we will show it works in the demo |
|---|---|---|
| 1 | As a player, I want my stars and words saved to my account so that I can continue on any phone. | Log in on a phone using mobile data, finish Level 1, then log in on a second phone and show the same stars. Show the row in RDS. |
| 2 | As an admin, I want to upload a list of Khmer words at once so that I don't fill in 120 forms. | Upload `words.json` to S3. Show the report in S3, the new words on the admin Words page, and a word with a wrong split listed as rejected. |
| 3 | As an admin, I want to open the admin website from anywhere so that I can manage words and levels. | Open the S3 website URL, log in as admin, edit a word and see the change in the app. |
| 4 | As a player, I want to see the leaderboard so that I can compare my stars with others. | Two accounts finish levels; the leaderboard on the phone shows them in order (stars, then score). |

### Stretch goals (only after the minimum works)

- Daily Challenge reset at midnight Cambodia time (EventBridge and Lambda).
- Leaderboard cache refreshed every 10 minutes (EventBridge and Lambda).
- HTTPS with a domain name, an ACM certificate and CloudFront for the admin website.
- RDS Multi-AZ, so the database survives a zone failure.
- OTP by SMS (SNS) and email verification (SES), which are already in our project's future plan.

## 3. Architecture

<!-- Required: replace YOUR_ARCHBOARD_SHARE_URL with the link from Share > Create read-only link > Copy link. Keep both lines below. -->
[Explore the architecture in Archboard](YOUR_ARCHBOARD_SHARE_URL)

![Architecture diagram](../architecture/architecture.svg)

The NestJS API runs on two EC2 instances in private subnets, in two Availability Zones, behind a load balancer. The database is Amazon RDS for PostgreSQL in private subnets, so all application data stays inside the VPC. The admin website is a static site in S3. Uploaded word lists are checked by a Lambda function.

The game rules run on the phone (Flutter), so the servers only handle accounts, content, progress and the leaderboard. That keeps the API small.

### How a request moves through it

User story 1 (save progress):

1. The player finishes a level. The Flutter app sends `POST /api/progress/result` with the player's token to `teamX-alb`.
2. `teamX-alb` forwards it to `teamX-api-a` or `teamX-api-b`, only to an instance that passes the health check (`GET /api/health`).
3. The API checks the token and saves the stars, score and words to `teamX-db`. It keeps the best result per level.
4. On another phone, the player logs in and the app loads the same progress with `GET /api/progress/me`.

**Event flow** (user story 2). When an object is created under `imports/words/` in `teamX-imports-<account-id>`, it triggers the Lambda function `teamX-import-words`. The function checks every word (piece 1 + piece 2 must equal the word), saves the good words to `teamX-db` and writes a report under `imports/reports/`. The output prefix differs from the trigger prefix, so the function cannot trigger itself. Details are in the [Lambda plan](../lambda/lambda-plan.md).

### Design decisions

| Decision | Why | What we give up |
|---|---|---|
| Two Availability Zones for the API | The API stays reachable if one zone fails. | A second instance costs more. |
| RDS PostgreSQL inside the VPC | Our backend already uses PostgreSQL and TypeORM migrations. The database has no public access, and the API reaches it without leaving AWS. | We pay for RDS instead of running PostgreSQL ourselves, and we manage one more service. |
| RDS Single-AZ for now | It costs half as much as Multi-AZ during development. | If the database's zone fails, users can't save progress until it's back. Guests can still play, because the game runs on the phone. Multi-AZ is a stretch goal. |
| NAT gateway only during setup | The servers need the internet only to install packages. The database is in the VPC, and Lambda reaches S3 through a free S3 gateway endpoint. | We create the NAT gateway each time we install or update packages, then delete it. |
| Lambda for word imports | Checking and saving a long list doesn't use the API servers, and it runs only when a file arrives. | The result appears a few seconds later, in a report file, not on screen. |
| Admin website as an S3 static site | No server is needed for HTML, CSS and JavaScript files. The API already allows the admin site through CORS (`FRONTEND_URL`). | S3 website URLs use HTTP only. HTTPS needs CloudFront and a certificate (stretch goal). |

### If one Availability Zone fails

The load balancer stops sending requests to the instance in the failed zone, and the other instance keeps serving players. S3 and Lambda keep running. If the failed zone is the one with `teamX-db`, the API can't save progress or log users in until the database is back. Players can still play as guests, because the game rules and the first levels are inside the app. Turning on Multi-AZ would remove this risk.

## 4. AWS services

| Service | Block name(s) in the diagram | What it does in our app | Why this service (one line) |
|---|---|---|---|
| VPC | `teamX-vpc`, `teamX-public-a`, `teamX-public-b`, `teamX-app-a`, `teamX-app-b`, `teamX-data-a`, `teamX-data-b` | Separates public, application and database resources. | Only the load balancer accepts internet requests. |
| Application Load Balancer | `teamX-alb` | Shares API requests between two servers. | Health checks on `/api/health` skip a failed server. |
| EC2 | `teamX-api-a`, `teamX-api-b` | Run the NestJS API. | Full control of the Node.js runtime, same as on our laptops. |
| RDS for PostgreSQL | `teamX-db` | Stores users, words, levels, progress and the leaderboard. | Managed PostgreSQL with automatic backups, matching our backend. |
| S3 | `teamX-admin-web-<account-id>`, `teamX-imports-<account-id>` | Hosts the admin website, and stores uploaded word lists and their reports. | Durable file storage with static hosting and upload events. |
| Lambda | `teamX-import-words` | Checks each uploaded word list and saves the good words. | Runs only when a file arrives. |
| NAT gateway | `teamX-nat` | Lets private servers download packages during setup. | Outbound only, no inbound access. Deleted after setup. |
| VPC gateway endpoint for S3 | `teamX-s3-endpoint` | Lets Lambda in the VPC read and write S3. | Free, and no NAT gateway is needed. |
| CloudWatch Logs | `/aws/lambda/teamX-import-words`, API logs | Keeps logs from Lambda and the API. | Needed to check imports and debug. |

## 5. Cost estimate

Estimate for one month in `us-east-1`, everything running all month (730 hours), NAT gateway deleted after setup.

- **Shared link to the estimate:** [Link Cost Estimate](YOUR_PRICING_CALCULATOR_LINK)
- **Monthly total (USD):** about 78.60 (check against the Pricing Calculator and use its exact total)
- **The three most expensive items:**

| Item | Settings | Monthly cost (USD) |
|---|---|---|
| EC2 | 2 x t3.small, Linux, On-Demand, 730 hours | 30.37 |
| Application Load Balancer | 1 load balancer, 730 hours, 1 LCU | 22.27 |
| RDS for PostgreSQL | 1 x db.t3.micro, Single-AZ, 730 hours, 20 GB gp3 storage | 15.44 |

The rest of the total is 2 public IPv4 addresses for the load balancer (7.30) and 2 x 20 GB gp3 disks for EC2 (3.20). S3 (under 1 GB), Lambda, the S3 gateway endpoint and basic CloudWatch Logs are expected to stay within the free tier or cost a few cents. If the NAT gateway ran all month, it would add about 36.50 (gateway plus its IPv4 address), so we create it only when we need it.

![Pricing Calculator estimate summary](images/01-cost-estimate.png)

**Staging budget: 50 USD on the AWS Learner Lab.** The full setup costs about 0.11 USD per running hour. We plan up to 20 hours a week for three weeks, about 13 USD including storage that is kept while resources are stopped, and we pause to review if spending reaches 40 USD. At the end of every session we stop both EC2 instances and the RDS instance, delete the load balancer and any NAT gateway, and release unused Elastic IP addresses.

## 6. Team and roles

| Member | Student ID | Role | Owns in the diagram | Backup for |
|---|---|---|---|---|
| SOEUN SEREYVATH | e20220907 | Infrastructure | VPC, subnets, load balancer, EC2 instances, NAT gateway | Events |
| THOUNG SOKET | e20220586 | Backend and database | API on EC2, RDS, migrations | Infrastructure |
| THOU THEARO | e20220910 | Events and content | Import bucket, Lambda, word list | Backend and database |
| SOPHAL MENGCHHIV | e20221053 | Admin website | Admin web bucket, how the admin site calls the API | Quality and documents |
| SOEURY SREYNO | e20220908 | Mobile app, quality and documents | How the app calls the load balancer, test proof, diagram file, this report | Admin website |

## 7. Risks

| Risk | What we will do if it happens |
|---|---|
| The Learner Lab does not allow a service or role. | Use `LabRole`, and keep optional services as stretch goals. |
| The lab budget runs out. | Stop or delete resources after each session and check spending every week. |
| Lambda can't reach RDS or S3 from inside the VPC. | Test the security groups and the S3 gateway endpoint early with a small test file. |
| The Android release build blocks HTTP (no HTTPS without a domain). | Demo with the debug build, which allows HTTP, and keep HTTPS as a stretch goal. |
| The same team also has the Project Management course deadlines. | The cloud work deploys the code we already build for that course; no second app. Cloud tasks start after the Sprint 2 code is ready. |
| Only one member understands a part. | The backup member repeats the setup with the owner. |

## 8. Plan until the next milestone

Work starts on Monday 4 January 2027.

| Task | Owner | Done when | Due |
|---|---|---|---|
| Set up a budget check, the VPC, subnets and security groups | SOEUN SEREYVATH | The network matches the diagram and spending is recorded. | 4 Jan |
| Add the load balancer and both instances | SOEUN SEREYVATH | `GET /api/health` answers through the load balancer from both instances. | 6 Jan |
| Create RDS, run the migrations and connect the API | THOUNG SOKET | The health check shows `"database": "connected"` on both instances. | 8 Jan |
| Host the admin website on S3 and connect it to the API | SOPHAL MENGCHHIV | Admin login works from the S3 website URL. | 10 Jan |
| Deploy and test the import function | THOU THEARO | An uploaded word list is saved to RDS and a report appears in S3. | 12 Jan |
| Point the mobile app at the load balancer, record test proof, cost and cleanup steps | SOEURY SREYNO | A phone on mobile data saves progress; screenshots and checklist are in the repository. | 13 Jan |

## AI note (optional)

One suggestion an AI tool gave the team and how you checked it.

---

## Before the leader sends

- [x] The read-only Archboard link opens in a private window without signing in and shows the same version as the SVG.
- [x] The diagram was exported from the editor with **Export SVG picture** and is at `docs/architecture/architecture.svg`.
- [x] The SVG reopens in Archboard with editable blocks. The network, compute, data and event paths match our report.
- [x] GitHub shows the diagram and cost screenshot. Explore the diagram opens in the course workspace.
- [x] **Check the repository** on the course website shows every file as **Ready**.
- [x] Every member has read this report and agrees with it.
- [x] The reviewed pull request is merged. The leader will send the latest commit.
