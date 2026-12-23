# Functional inventory (JavaFX 1.3 edition)

| Workflow | Client entry | Backend operations | Client-side rules | State |
| --- | --- | --- | --- | --- |
| Sign in / out, role gating | `Main.fx` doLogin/doLogout | `/api/login`, `/api/logout`, `auth/whoami` | permission check hides actions | Source written, not run |
| Customer search and detail | `Main.fx` searchCustomers/openCustomer | `customers/search`, `customers/get` | none | Source written, not run |
| Create customer | `Main.fx` createCustomer | `customers/create` | name <= 80, DOB real date not future | Source written, not run |
| Update customer / add property | ApiClient only (UI shows property in detail; add-property is exposed in `ApiClient.fx` but has no screen) | `customers/update`, `customers/add_property` | year 1700..now, construction enum, amount parse | Source written, not run |
| Quote with premium estimate | `Main.fx` submitQuote | `policies/quote` | sum, deductible, date, estimate (display only) | Source written, not run |
| Policy search, bind, activate | `Main.fx` searchPolicies/advance | `policies/search`, `policies/get`, `policies/bind`, `policies/activate` | status machine | Source written, not run |
| FNOL | `Main.fx` submitFnol | `claims/fnol` | date not future, description <= 400 | Source written, not run |
| Claim work | `Main.fx` claimAction | `claims/search`, `claims/get`, `claims/set_reserve`, `claims/pay`, `claims/settle`, `claims/deny`, `claims/close`, `claims/flag_fraud` | claim status machine, positive payment | Source written, not run |

Not implemented here: offline cache and outbox, reports, billing, administration, documents (the shared backend has them; this client does not call them). Contract proven against the live backend: [API_CONTRACT.md](API_CONTRACT.md).
