# groundwork

A small platform built from nothing: AWS network and host in OpenTofu, server
configuration in Ansible, a containerised payment service, and alerting on the
transactions themselves.

```
OpenTofu ──► VPC + EC2 host, no open ports
Ansible  ──► Docker ──► payments ──► Prometheus ──► Alertmanager
             (over SSM)                   └──► Grafana
```

## Try it

Needs Docker with Compose.

```bash
cp .env.example .env      # set GRAFANA_ADMIN_PASSWORD
make up
```

Grafana is on http://localhost:3000 (user `admin`), dashboard **Payments**.
To see an alert, set `FAILURE_RATE=0.3` in `.env` and run `make up` again:
`PaymentFailureRatioHigh` is pending within a minute and fires after five.

## What is here

| Path | Contents |
|---|---|
| `app/` | Demo payment service with a traffic simulator |
| `monitoring/` | Alert rules, their unit tests, Grafana dashboard |
| `infra/` | OpenTofu modules and tests on a mocked AWS provider |
| `ansible/` | Roles: `docker`, `stack`, `wireguard`, `immich` |
| `.github/workflows/` | Checks, plan on pull request, manual deploy |

## Decisions

- **Alert on the failure ratio, with a traffic floor.** One failed payment at
  night should not page anyone. A provider that goes silent has its own alert,
  because it produces no failures to count.
- **No open SSH port.** Ansible connects through AWS Systems Manager, and a
  variable check rejects port 22.
- **CI holds no AWS keys.** Workflows assume a role through OIDC.
- **Deploy by digest.** The playbook refuses an image that is not pinned.

## Limits

- One host, no high availability: this is a demo.
- Alertmanager has no receiver configured, so alerts stay in its UI.
- The AWS plan and deploy workflows need an account, a state bucket and an
  OIDC role, which this repository does not create.
