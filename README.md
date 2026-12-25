# 🚗 Vehicle Service Management

A full-stack service center management application built with **Spring Boot** and **Flutter Web**.
Manage vehicles and service records, see which vehicles are due for service, and email invoices to customers.

---

## ✨ Features

- **First-time setup:** the admin enters the service center name, username and password. There is no default account.
- **Secure login:** JWT authentication.
- **Dashboard:** totals, vehicles needing attention, revenue for the last 6 months, services by type and recent services.
- **Vehicles:** add, edit and delete; search by owner, phone or vehicle number; sorting and pagination; detail page with service history. Duplicate vehicle numbers are rejected.
- **Service records:** add, edit and delete, with date validation, sorting and pagination.
- **Service status:** Overdue, Due soon (within 30 days) or On track.
- **Email invoices:** generate a PDF bill and send it to the customer.

---


## 🖼️ Screenshots

### Login
<img src="Screenshots/Login.png" width="900"/>

### Dashboard
<img src="Screenshots/DashBoard-1.png" width="900"/>
<img src="Screenshots/Dashboard-2.png" width="900"/>

### Vehicles
<table>
  <tr>
    <td><img src="Screenshots/Vehicle.png" width="480"/></td>
    <td><img src="Screenshots/Add_Vehicle.png" width="480"/></td>
  </tr>
  <tr>
    <td colspan="2"><img src="Screenshots/Vehicle_Details.png" width="480"/></td>
  </tr>
</table>

### Service Records
<table>
  <tr>
    <td><img src="Screenshots/Service_Record.png" width="480"/></td>
    <td><img src="Screenshots/Add_Service.png" width="480"/></td>
  </tr>
</table>

---


## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| Backend | Java 17, Spring Boot 4.1, Spring Security |
| Authentication | JWT (JJWT), BCrypt |
| Database | MySQL 8, Spring Data JPA, Hibernate |
| PDF and email | OpenPDF, Spring Mail (Gmail SMTP) |
| Frontend | Flutter Web, flutter_bloc, go_router, Dio |
| Build | Maven, Flutter |

---

## 📁 Project Structure

```
Vehicle-Service-Management/
├── Backend/vehicle-service-tracker/
│   └── src/main/java/org/example/vehicleservicetracker/
│       ├── controller/   # REST endpoints
│       ├── service/      # Business logic
│       ├── repository/   # Database access
│       ├── entity/       # JPA entities
│       ├── dto/          # Request and response objects
│       ├── security/     # JWT and Spring Security
│       ├── exception/    # Global error handling
│       └── util/
└── Flutter-Frontend/vehicle_service_frontend/
    └── lib/
        ├── blocs/        # State management
        ├── core/         # Router, theme, constants
        ├── models/
        ├── screens/
        ├── services/     # API and token storage
        └── widgets/
```

---

## 🔌 REST API

All endpoints except setup and login need an admin token: `Authorization: Bearer <token>`.

| Method | Endpoint | Description |
|---|---|---|
| GET | `/api/setup/status` | Check whether setup is needed |
| POST | `/api/setup` | Create the admin (first launch only) |
| POST | `/api/auth/login` | Log in |
| GET | `/api/auth/me` | Current user |
| POST | `/api/auth/change-password` | Change password |
| GET, POST | `/api/vehicles` | List or add vehicles |
| GET, PUT, DELETE | `/api/vehicles/{id}` | View, update or delete |
| GET | `/api/vehicles/{id}/details` | Vehicle with service history |
| GET | `/api/vehicles/page` | Search, sort and paginate |
| GET, POST | `/api/services` | List or add service records |
| GET, PUT, DELETE | `/api/services/{id}` | View, update or delete |
| GET | `/api/services/vehicle/{vehicleId}` | Records for one vehicle |
| GET | `/api/services/page` | Sort and paginate |
| GET | `/api/services/dashboard` | Dashboard summary |
| POST | `/api/services/{id}/invoice/email` | Email the PDF invoice |

---

## 🚀 Run Locally

**Requirements:** Java 17, MySQL 8, Flutter SDK, Chrome.

### 1. Database
```sql
CREATE DATABASE vehicle_service_db;
```
Tables are created automatically.

### 2. Environment variables

| Variable | Purpose |
|---|---|
| `DB_PASSWORD` | MySQL password |
| `JWT_SECRET` | Token signing key, 32+ characters |
| `MAIL_USERNAME` | Gmail address used to send invoices |
| `MAIL_APP_PASSWORD` | Gmail app password |

The mail variables are only needed for sending invoices.

### 3. Backend
```bash
cd Backend/vehicle-service-tracker
./mvnw spring-boot:run      # Windows: mvnw.cmd spring-boot:run
```

### 4. Frontend
```bash
cd Flutter-Frontend/vehicle_service_frontend
flutter pub get
flutter run -d chrome
```

Complete the setup screen on first launch, then log in.

---

**Pratik Ekande** · Java and Flutter Developer
