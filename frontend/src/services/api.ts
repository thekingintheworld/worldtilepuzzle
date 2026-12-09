import axios from 'axios'

// One shared Axios instance for the whole app.
// '/api' is forwarded to the NestJS backend by the Vite proxy (see vite.config.ts).
const api = axios.create({
  baseURL: '/api',
  withCredentials: true,
})

export default api
