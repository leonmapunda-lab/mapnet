# MapNET Hotspot Platform

**Broadband Everywhere.** A multi-tenant, white-label platform for selling and managing public Wi-Fi in Tanzania. It has five parts:

| Capability | What it does |
|---|---|
| Hotspot Billing | Packages, vouchers, mobile money (M-Pesa, Mixx by Yas, Airtel Money, HaloPesa), automatic activation and expiry, wallets and withdrawals |
| Hotspot Management | Sites, devices, bandwidth limits, captive portal settings, connected devices and session logs |
| Captive Portal | Branded mobile-first login/payment page shown when users join the Wi-Fi |
| RADIUS / AAA | FreeRADIUS 3.2 on the same PostgreSQL database: authentication, speed/time/data limits, accounting, CoA/disconnect |
| Network Monitoring (NMS) | Heartbeats and controller polling, offline/CPU/WAN alerts with SMS, escalation, uptime and network map |

User environments: **Super Administrator**, **System Support**, **Partner** (white-label reseller), **Tenant** (Wi-Fi operator) with **Agents**, and **End users** (captive portal, customer web app, Android/iOS app).

## Technology choice

TypeScript end to end, so one team can maintain every layer and share types.

| Layer | Technology |
|---|---|
| API | Node.js 22, NestJS 10, clean architecture (domain → application → infrastructure → interfaces), OpenAPI 3 |
| Database | **PostgreSQL 16** (application schema + FreeRADIUS schema in one database) |
| Cache / locks | Redis 7 (job locks across API nodes) |
| AAA | FreeRADIUS 3.2 with `rlm_sql` (PostgreSQL) |
| Web | React 18 + Vite + TypeScript (admin, partner, tenant, captive portal, customer web) |
| Mobile | React Native (Expo SDK 52) for Android and iOS |
| Delivery | Docker Compose, Nginx, GitHub Actions CI |

## Repository layout

```
apps/api      NestJS API – src/modules/<context>/{domain,application,infrastructure,interfaces}
              contexts: identity, platform, network, commerce, engagement
apps/web      React web portal (all internal roles + captive portal + customer web app)
apps/mobile   Expo React Native customer app
infra/        FreeRADIUS config, Nginx config
docker-compose.yml, .github/workflows/ci.yml
```

### Clean architecture rules
* **Domain** (`domain/*.ts`): pure business rules (lockout, OTP policy, billing state machine, RADIUS attributes, withdrawal rules, voucher validation). No framework imports; covered by unit tests.
* **Application** (`application/*.ts`): use cases and **ports** (abstract classes such as `PaymentGateway`, `SmsSender`, `NetworkVendorAdapter`, `RadiusClient`, `AccessProvisioner`, `Ledger`, `Notifier`).
* **Infrastructure**: adapters implementing the ports (PostgreSQL repositories, Selcom/AzamPay/Sandbox gateways, Beem/NextSMS, MikroTik/Omada/UniFi/Ruijie, radclient).
* **Interfaces**: HTTP controllers and DTO validation. A global guard enforces JWT/API-key authentication, MFA-issued sessions, RBAC permissions and read-only support sessions.
* Modules talk through **ports and domain events** (`payment.succeeded`, `device.offline`, …), not each other's internals.

## Quick start (development)

```bash
# 1. PostgreSQL 16 and Redis running locally
createdb mapnet
cd apps/api && cp .env.example .env && npm install
SEED_DEMO=true npm run seed        # migrations + roles + plans + demo data
npm run dev                        # http://localhost:4000/api/docs
cd ../web && npm install && npm run dev    # http://localhost:5173
cd ../mobile && npm install && npm start   # Expo; set EXPO_PUBLIC_API_URL
```

Demo accounts (password `MapNet@2026`; authenticator secret `KVKFKRCPNZQUYMLXOVYDSQKJKZDTSRLD`, add it to Google/Microsoft Authenticator):

| Role | Login |
|---|---|
| Super Administrator | admin@mapnet.co.tz |
| System Support | support@mapnet.co.tz |
| Partner | partner@dodomaconnect.co.tz |
| Tenant owner | ops@mapnet.co.tz |
| Agent | agent@mapnet.co.tz |

Captive portal preview: `http://localhost:5173/p/kijiwe-mlimwa` (the sandbox gateway approves payments after 3 seconds; numbers ending in `000` are declined).

## Production

```bash
cp apps/api/.env.example apps/api/.env   # set JWT_SECRET, ENCRYPTION_KEY, gateway and SMS keys
DB_PASSWORD=<strong> docker compose up -d --build
docker compose exec api node dist/infrastructure/database/seed.js   # roles, plans, admin
```

* Put TLS in front (Caddy with on-demand TLS for partner custom domains, or a load balancer).
* Run two RADIUS containers (active/standby) and point NAS devices at both.
* Back up PostgreSQL with WAL archiving (RPO 1 h) and daily encrypted base backups kept 30 days.

## Integrations (all behind ports)

| Dependency | Adapter(s) | Configure |
|---|---|---|
| Mobile money collections and payouts | `SelcomGateway`, `AzamPayGateway`, `SandboxGateway` | `PAYMENT_PROVIDERS`, `SELCOM_*`, `AZAMPAY_*` |
| SMS | `BeemSmsSender`, `NextSmsSender`, `ConsoleSmsSender` | `SMS_PROVIDER`, `BEEM_*`, `NEXTSMS_*` |
| Email / Push | `SmtpEmailSender`, `FcmPushSender` | `SMTP_URL`, `FCM_SERVER_KEY` |
| Routers / controllers | `MikrotikAdapter` (script + REST), `OmadaAdapter` (Open API), `UnifiAdapter`, `RuijieAdapter` | per device in the portal |
| RADIUS CoA | `RadclientRadiusClient` | `RADIUS_COA_PORT` |
| Your systems | REST API with API keys, HMAC-signed webhooks | Integrations page |

Adding a provider = one new class implementing the port + one line in the module provider list.

Gateway and vendor endpoints follow the providers' public documentation. Confirm them with each provider's sandbox and merchant credentials before going live.

## Tests

```bash
cd apps/api
NODE_ENV=test npx jest --forceExit     # 24 domain unit tests + 36 end-to-end flows on real PostgreSQL
```

## API

OpenAPI 3: `GET /api/openapi.json`, Swagger UI at `/api/docs`. Base path `/api/v1`. Authentication: `Authorization: Bearer <access token>` or `x-api-key: mn_live_…`.

## Android app (APK)

See [BUILD-APK.md](BUILD-APK.md) to build the installable APK on GitHub Actions or Expo EAS and connect it to your server.
