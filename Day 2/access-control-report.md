
# Linux User, Group & Access Management

## 1. Project Overview
Implement role-based access control for a simulated
enterprise Linux server.

## 2. Environment
- OS: Ubuntu Server 26.04.1 LTS
- Hostname: UBUNTUTest
- Platform: Oracle VirtualBox

## 3. User and Group Inventory
| User | Primary Group | Additional Group |
|---|---|---|
| appadmin | appteam | - |
| dbauser | dbateam | - |
| sysadmin | infra | sudo |

## 4. Directory Structure
/opt/company/
├── app/
├── database/
└── infrastructure/

## 5. Permission Matrix
| Directory | Owner | Group | Permission |
|---|---|---|---|
| app | appadmin | appteam | 2770 |
| database | dbauser | dbateam | 2770 |
| infrastructure | sysadmin | infra | 2770 |

## 6. Access Testing
- appadmin -> app: Allowed
- appadmin -> database: Denied
- dbauser -> database: Allowed
- dbauser -> app: Denied
- sysadmin -> infrastructure: Allowed
- sysadmin -> database: Denied (non-root test)

## 7. Security Considerations
- Apply least privilege.
- Restrict access by group ownership.
- Grant sudo only when required.
- Review user and group membership periodically.
- Protect credentials and sensitive files.

## 8. Conclusion
The access control implementation was tested
using separate Linux user identities.
Document the actual test results here.
