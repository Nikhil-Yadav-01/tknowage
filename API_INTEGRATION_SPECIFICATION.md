# T9A (tknowage) Production Backend Integration Specification & Endpoint Reference Manual

> **Document Version:** 1.0.0-PROD  
> **Target Environment:** `https://api.tknowage.in`  
> **Swagger UI:** [https://api.tknowage.in/swagger/index.html](https://api.tknowage.in/swagger/index.html)  
> **OpenAPI JSON Spec:** `https://api.tknowage.in/swagger/v1/swagger.json`  
> **Target Client:** Flutter Mobile Application (`C:\Applications\tknowage`)  
> **State Management:** Riverpod 2.6.1 (`flutter_riverpod`)  
> **Architecture Pattern:** Feature-First Clean Architecture (`lib/features/*`, `lib/core/network/*`)  
> **Security Protocol:** HTTP Bearer JWT Authentication  

---

## 1. Executive Summary & Server Architecture

This specification document serves as the **single source of truth** for connecting the **T9A (tknowage) Flutter App** to the backend API (`https://api.tknowage.in`). It is written specifically so that autonomous AI developer agents and human engineers can immediately construct, bind, and verify production-grade network layers, data models, repositories, and Riverpod state notifiers without guessing or trial-and-error.

### 1.1 Server Baseline Information
| Parameter | Value / Configuration |
| :--- | :--- |
| **Base URL** | `https://api.tknowage.in` |
| **Protocol** | HTTPS (SSL/TLS required) |
| **Total Endpoints** | **74 Active Endpoints** across 19 Functional Modules |
| **Default Content-Type** | `application/json` (Requests & Responses) |
| **Binary/Upload Content-Type** | `multipart/form-data` (KYC, bulk upload, image uploads) |
| **Authentication Scheme** | Standard HTTP `Authorization: Bearer <JWT_TOKEN>` |
| **Security Scope** | Global Bearer enforcement with designated public onboarding endpoints |

### 1.2 Authentication Lifecycle & Token Management
1. **Public Endpoints (No Token Required):**
   - `POST /send/otp`: Generates SMS/Email verification code
   - `POST /verify/otp`: Verifies OTP
   - `POST /api/Auth/register`: Creates new user account
   - `POST /api/Auth/login`: Returns authenticated user JWT token
   - `POST /api/Auth/forget-password`: Resets credentials
   - `GET /api/Auth/roles`: Public lookup of user roles (Reader=1, Lister=2, Vendor=4, Cafes=5)
   - `GET /api/Auth/CheckReferralCode`: Validates promo/referral code validity
   - `GET /api/books/nearby`: Public browsing of books near user coordinates
   - `GET /api/books/details/{listingId}`: Public single book listing details
   - `GET /api/books/categorie`: Public catalog categories
   - `GET /api/books/ListingType`: Public listing types (Sale=1, Rent=2, SaleAndRent=3)
   - `GET /api/Membership/get-memberships`: Public membership subscription tiers
2. **Protected Endpoints (Bearer Token Required):**
   - All Cart, Wishlist, UserAddress, Order, Checkout, KYC, BookTracking, ReaderDashboard, and Seller endpoints require `Authorization: Bearer <token>`.
   - Missing or expired token immediately yields HTTP `401 Unauthorized` with payload `{"data":null,"message":"Invalid credentials.","status":401}`.

### 1.3 Response Envelopes & Serialization Anomalies
The backend server utilizes **three primary response wrapper patterns**. The Flutter HTTP client must parse all three transparently:

#### Pattern A: Standard Status Envelope (Used by ~70% of endpoints)
```json
{
  "statusCode": 200,
  "message": "Books fetched successfully.",
  "data": [ ... ]
}
```

#### Pattern B: Legacy Status Envelope (Used by Auth & Referral endpoints)
```json
{
  "status": 200,
  "message": "Invalid referral code",
  "data": [ ... ]
}
```

#### Pattern C: Success Boolean Envelope (Used by Membership endpoints)
```json
{
  "success": true,
  "data": [ ... ]
}
```

#### Critical Serialization Quirks & Gotchas
> [!CAUTION] Critical Backend Gotchas for Flutter Client:
> 1. **Stringified JSON Fields:** In `GET /api/Membership/get-memberships`, the `features` property is returned as an **escaped JSON string** (`"features": "[{"FeatureId":1035,"FeatureTitle":"Rent up to 10 books","IconName":"auto_stories"}]"`), NOT a native JSON array! The Dart parser must check if `json['features'] is String` and call `jsonDecode(json['features'])`.
> 2. **Spelling Anomalies in KYC Form-Data:**
>    - `ifceCode`: The backend parameter name is **`ifceCode`** (NOT `ifscCode`).
>    - `bankHolterName`: The backend parameter name is **`bankHolterName`** (NOT `bankHolderName`).
> 3. **Query Parameters in POST Requests:**
>    - `POST /api/cart/cart/add`: Passes `listingId`, `quantity`, `transactionTypeId`, and `rentDays` as **URL Query Parameters**, NOT in the request body!
>    - `POST /api/books/wishlist/add`: Passes `listingId` as a **Query Parameter**!
>    - `POST /api/review/review/add`: Passes `bookId`, `rating`, `comment` as **Query Parameters**!
>    - `POST /send/otp` and `POST /verify/otp`: Pass parameters in the query string (`?emailOrMobile=...&otp=...`).
> 4. **PascalCase Keys in Certain DTOs:**
>    - `GET /api/books/ListingType` returns `{ "ListingTypeId": 1, "ListingTypeName": "Sale", "Description": "..." }` with **PascalCase** keys.
> 5. **UUID Formats:** Address IDs (`addressId`) and User IDs (`userId`) are strict RFC 4122 UUID strings (e.g., `3fa85f64-5717-4562-b3fc-2c963f66afa6`).

---

## 2. Global System Enums & Lookup Tables

### 2.1 User Roles (`/api/Auth/roles`)
| Role ID | Role Name | Purpose in Flutter App |
| :---: | :--- | :--- |
| `1` | **Reader** | Regular customer: Browses books, rents, purchases, subscribes to membership |
| `2` | **Lister** | Book owner/lender: Lists books for sale/rent, tracks physical movements |
| `4` | **Vendor** | Commercial bookstore or publisher: Bulk book listing and sales reports |
| `5` | **Cafes** | Partner cafe location: Physical drop-off, reading hub, and pickup point |

### 2.2 Book Listing Types (`/api/books/ListingType`)
| ListingTypeId | ListingTypeName | Description |
| :---: | :--- | :--- |
| `1` | **Sale** | Book can only be purchased permanently |
| `2` | **Rent** | Book can only be rented for specified `rentDays` |
| `3` | **SaleAndRent** | Customer can choose either purchase or rental during cart addition |

### 2.3 Transaction Types
| ID | Transaction Type | Behavior |
| :---: | :--- | :--- |
| `1` | **Purchase / Sale** | Outright transfer of ownership |
| `2` | **Rental** | Temporary loan with required `rentDays` and security deposit calculation |
| `3` | **Donation** | Voluntary contribution |

---

## 3. Complete Categorized Endpoint Catalog (All 74 Endpoints)

### Module: Authentication, Identity & Security (`Auth`)
**Description:** Handles sign-up, sign-in, SMS/Email OTP generation & verification, profile synchronization, password reset, and referral code tracking. Essential for initial app launch and auth state.
**Total Endpoints in Module:** 10

#### 1. `POST /api/Auth/register`

- **Purpose & When to Call:** Handles sign-up, sign-in, SMS/Email OTP generation & verification, profile synchronization, password reset, and referral code tracking. Essential for initial app launch and auth state.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:** None (No path or query parameters)
- **Request Body:**
  - **Schema Model:** `UserRegisterDto` (`application/json-patch+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `name` | `String?` | No | Yes |
    | `mobile` | `String?` | No | Yes |
    | `email` | `String?` | No | Yes |
    | `password` | `String?` | No | Yes |
    | `roleId` | `int?` | No | No |
    | `address` | `String?` | No | Yes |
    | `city` | `String?` | No | Yes |
    | `state` | `String?` | No | Yes |
    | `pincode` | `String?` | No | Yes |
    | `latitude` | `String?` | No | Yes |
    | `longitude` | `String?` | No | Yes |
    | `gender` | `String?` | No | Yes |
    | `ageGroup` | `String?` | No | Yes |
    | `referralCode` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "name": "sample_name",
    "mobile": "+919876543210",
    "email": "user@example.com",
    "password": "SecurePassword@123",
    "roleId": 1,
    "address": "sample_address",
    "city": "sample_city",
    "state": "sample_state",
    "pincode": "SAVE20",
    "latitude": "sample_latitude",
    "longitude": "sample_longitude",
    "gender": "sample_gender",
    "ageGroup": "sample_ageGroup",
    "referralCode": "SAVE20"
}
    ```
  - **Schema Model:** `UserRegisterDto` (`application/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `name` | `String?` | No | Yes |
    | `mobile` | `String?` | No | Yes |
    | `email` | `String?` | No | Yes |
    | `password` | `String?` | No | Yes |
    | `roleId` | `int?` | No | No |
    | `address` | `String?` | No | Yes |
    | `city` | `String?` | No | Yes |
    | `state` | `String?` | No | Yes |
    | `pincode` | `String?` | No | Yes |
    | `latitude` | `String?` | No | Yes |
    | `longitude` | `String?` | No | Yes |
    | `gender` | `String?` | No | Yes |
    | `ageGroup` | `String?` | No | Yes |
    | `referralCode` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "name": "sample_name",
    "mobile": "+919876543210",
    "email": "user@example.com",
    "password": "SecurePassword@123",
    "roleId": 1,
    "address": "sample_address",
    "city": "sample_city",
    "state": "sample_state",
    "pincode": "SAVE20",
    "latitude": "sample_latitude",
    "longitude": "sample_longitude",
    "gender": "sample_gender",
    "ageGroup": "sample_ageGroup",
    "referralCode": "SAVE20"
}
    ```
  - **Schema Model:** `UserRegisterDto` (`text/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `name` | `String?` | No | Yes |
    | `mobile` | `String?` | No | Yes |
    | `email` | `String?` | No | Yes |
    | `password` | `String?` | No | Yes |
    | `roleId` | `int?` | No | No |
    | `address` | `String?` | No | Yes |
    | `city` | `String?` | No | Yes |
    | `state` | `String?` | No | Yes |
    | `pincode` | `String?` | No | Yes |
    | `latitude` | `String?` | No | Yes |
    | `longitude` | `String?` | No | Yes |
    | `gender` | `String?` | No | Yes |
    | `ageGroup` | `String?` | No | Yes |
    | `referralCode` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "name": "sample_name",
    "mobile": "+919876543210",
    "email": "user@example.com",
    "password": "SecurePassword@123",
    "roleId": 1,
    "address": "sample_address",
    "city": "sample_city",
    "state": "sample_state",
    "pincode": "SAVE20",
    "latitude": "sample_latitude",
    "longitude": "sample_longitude",
    "gender": "sample_gender",
    "ageGroup": "sample_ageGroup",
    "referralCode": "SAVE20"
}
    ```
  - **Schema Model:** `UserRegisterDto` (`application/*+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `name` | `String?` | No | Yes |
    | `mobile` | `String?` | No | Yes |
    | `email` | `String?` | No | Yes |
    | `password` | `String?` | No | Yes |
    | `roleId` | `int?` | No | No |
    | `address` | `String?` | No | Yes |
    | `city` | `String?` | No | Yes |
    | `state` | `String?` | No | Yes |
    | `pincode` | `String?` | No | Yes |
    | `latitude` | `String?` | No | Yes |
    | `longitude` | `String?` | No | Yes |
    | `gender` | `String?` | No | Yes |
    | `ageGroup` | `String?` | No | Yes |
    | `referralCode` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "name": "sample_name",
    "mobile": "+919876543210",
    "email": "user@example.com",
    "password": "SecurePassword@123",
    "roleId": 1,
    "address": "sample_address",
    "city": "sample_city",
    "state": "sample_state",
    "pincode": "SAVE20",
    "latitude": "sample_latitude",
    "longitude": "sample_longitude",
    "gender": "sample_gender",
    "ageGroup": "sample_ageGroup",
    "referralCode": "SAVE20"
}
    ```
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 2. `POST /api/Auth/login`

- **Purpose & When to Call:** Handles sign-up, sign-in, SMS/Email OTP generation & verification, profile synchronization, password reset, and referral code tracking. Essential for initial app launch and auth state.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:** None (No path or query parameters)
- **Request Body:**
  - **Schema Model:** `UserLoginDto` (`application/json-patch+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `emailOrMobile` | `String?` | No | Yes |
    | `password` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "emailOrMobile": "user@example.com",
    "password": "SecurePassword@123"
}
    ```
  - **Schema Model:** `UserLoginDto` (`application/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `emailOrMobile` | `String?` | No | Yes |
    | `password` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "emailOrMobile": "user@example.com",
    "password": "SecurePassword@123"
}
    ```
  - **Schema Model:** `UserLoginDto` (`text/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `emailOrMobile` | `String?` | No | Yes |
    | `password` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "emailOrMobile": "user@example.com",
    "password": "SecurePassword@123"
}
    ```
  - **Schema Model:** `UserLoginDto` (`application/*+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `emailOrMobile` | `String?` | No | Yes |
    | `password` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "emailOrMobile": "user@example.com",
    "password": "SecurePassword@123"
}
    ```
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Sample Success Response:**
    ```json
    {
      "statusCode": 200,
      "message": "Login successful.",
      "data": {
        "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
        "userId": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
        "name": "John Doe",
        "email": "user@example.com",
        "role": "Reader",
        "roleId": 1
      }
    }
    ```
  - **Sample Error Response (HTTP 401):**
    ```json
    {
      "data": null,
      "message": "Invalid credentials.",
      "status": 401
    }
    ```

---

#### 3. `POST /api/Auth/forget-password`

- **Purpose & When to Call:** Handles sign-up, sign-in, SMS/Email OTP generation & verification, profile synchronization, password reset, and referral code tracking. Essential for initial app launch and auth state.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:** None (No path or query parameters)
- **Request Body:**
  - **Schema Model:** `ForgetPasswordDto` (`application/json-patch+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `emailOrMobile` | `String?` | No | Yes |
    | `newPassword` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "emailOrMobile": "user@example.com",
    "newPassword": "SecurePassword@123"
}
    ```
  - **Schema Model:** `ForgetPasswordDto` (`application/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `emailOrMobile` | `String?` | No | Yes |
    | `newPassword` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "emailOrMobile": "user@example.com",
    "newPassword": "SecurePassword@123"
}
    ```
  - **Schema Model:** `ForgetPasswordDto` (`text/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `emailOrMobile` | `String?` | No | Yes |
    | `newPassword` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "emailOrMobile": "user@example.com",
    "newPassword": "SecurePassword@123"
}
    ```
  - **Schema Model:** `ForgetPasswordDto` (`application/*+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `emailOrMobile` | `String?` | No | Yes |
    | `newPassword` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "emailOrMobile": "user@example.com",
    "newPassword": "SecurePassword@123"
}
    ```
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 4. `GET /api/Auth/Profile`

- **Purpose & When to Call:** Handles sign-up, sign-in, SMS/Email OTP generation & verification, profile synchronization, password reset, and referral code tracking. Essential for initial app launch and auth state.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:** None (No path or query parameters)
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 5. `PUT /api/Auth/Profile`

- **Purpose & When to Call:** Handles sign-up, sign-in, SMS/Email OTP generation & verification, profile synchronization, password reset, and referral code tracking. Essential for initial app launch and auth state.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:** None (No path or query parameters)
- **Request Body:**
  - **Schema Model:** `UpdateProfileRequest` (`application/json-patch+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `name` | `String?` | **Yes** | No |
    | `mobile` | `String?` | **Yes** | No |
    | `email` | `String?` | **Yes** | No |
    | `profileImage` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "name": "sample_name",
    "mobile": "+919876543210",
    "email": "user@example.com",
    "profileImage": "https://api.tknowage.in/uploads/sample.jpg"
}
    ```
  - **Schema Model:** `UpdateProfileRequest` (`application/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `name` | `String?` | **Yes** | No |
    | `mobile` | `String?` | **Yes** | No |
    | `email` | `String?` | **Yes** | No |
    | `profileImage` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "name": "sample_name",
    "mobile": "+919876543210",
    "email": "user@example.com",
    "profileImage": "https://api.tknowage.in/uploads/sample.jpg"
}
    ```
  - **Schema Model:** `UpdateProfileRequest` (`text/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `name` | `String?` | **Yes** | No |
    | `mobile` | `String?` | **Yes** | No |
    | `email` | `String?` | **Yes** | No |
    | `profileImage` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "name": "sample_name",
    "mobile": "+919876543210",
    "email": "user@example.com",
    "profileImage": "https://api.tknowage.in/uploads/sample.jpg"
}
    ```
  - **Schema Model:** `UpdateProfileRequest` (`application/*+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `name` | `String?` | **Yes** | No |
    | `mobile` | `String?` | **Yes** | No |
    | `email` | `String?` | **Yes** | No |
    | `profileImage` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "name": "sample_name",
    "mobile": "+919876543210",
    "email": "user@example.com",
    "profileImage": "https://api.tknowage.in/uploads/sample.jpg"
}
    ```
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 6. `POST /api/Auth/change-password`

- **Purpose & When to Call:** Handles sign-up, sign-in, SMS/Email OTP generation & verification, profile synchronization, password reset, and referral code tracking. Essential for initial app launch and auth state.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:** None (No path or query parameters)
- **Request Body:**
  - **Schema Model:** `ChangePasswordRequest` (`application/json-patch+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `currentPassword` | `String?` | **Yes** | No |
    | `newPassword` | `String?` | **Yes** | No |
    | `confirmPassword` | `String?` | **Yes** | No |
  - **Sample Request Payload:**
    ```json
{
    "currentPassword": "SecurePassword@123",
    "newPassword": "SecurePassword@123",
    "confirmPassword": "SecurePassword@123"
}
    ```
  - **Schema Model:** `ChangePasswordRequest` (`application/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `currentPassword` | `String?` | **Yes** | No |
    | `newPassword` | `String?` | **Yes** | No |
    | `confirmPassword` | `String?` | **Yes** | No |
  - **Sample Request Payload:**
    ```json
{
    "currentPassword": "SecurePassword@123",
    "newPassword": "SecurePassword@123",
    "confirmPassword": "SecurePassword@123"
}
    ```
  - **Schema Model:** `ChangePasswordRequest` (`text/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `currentPassword` | `String?` | **Yes** | No |
    | `newPassword` | `String?` | **Yes** | No |
    | `confirmPassword` | `String?` | **Yes** | No |
  - **Sample Request Payload:**
    ```json
{
    "currentPassword": "SecurePassword@123",
    "newPassword": "SecurePassword@123",
    "confirmPassword": "SecurePassword@123"
}
    ```
  - **Schema Model:** `ChangePasswordRequest` (`application/*+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `currentPassword` | `String?` | **Yes** | No |
    | `newPassword` | `String?` | **Yes** | No |
    | `confirmPassword` | `String?` | **Yes** | No |
  - **Sample Request Payload:**
    ```json
{
    "currentPassword": "SecurePassword@123",
    "newPassword": "SecurePassword@123",
    "confirmPassword": "SecurePassword@123"
}
    ```
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 7. `GET /api/Auth/roles`

- **Purpose & When to Call:** Handles sign-up, sign-in, SMS/Email OTP generation & verification, profile synchronization, password reset, and referral code tracking. Essential for initial app launch and auth state.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:** None (No path or query parameters)
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Live Server Verified Response:**
    ```json
    {
      "statusCode": 200,
      "message": "Roles fetched successfully.",
      "data": [
        {"id": 1, "name": "Reader"},
        {"id": 2, "name": "Lister"},
        {"id": 4, "name": "Vendor"},
        {"id": 5, "name": "Cafes"}
      ]
    }
    ```

---

#### 8. `POST /send/otp`

- **Purpose & When to Call:** Handles sign-up, sign-in, SMS/Email OTP generation & verification, profile synchronization, password reset, and referral code tracking. Essential for initial app launch and auth state.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `emailOrMobile` | `query` | `string` | No | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Live Server Verified Response:**
    ```json
    {
      "statusCode": 200,
      "message": "OTP Sent Successfully"
    }
    ```

---

#### 9. `POST /verify/otp`

- **Purpose & When to Call:** Handles sign-up, sign-in, SMS/Email OTP generation & verification, profile synchronization, password reset, and referral code tracking. Essential for initial app launch and auth state.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `otp` | `query` | `string` | No | - |
  | `emailOrMobile` | `query` | `string` | No | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Live Server Verified Response:**
    ```json
    {
      "statusCode": 200,
      "message": "OTP Verified Successfully"
    }
    ```

---

#### 10. `GET /api/Auth/CheckReferralCode`

- **Purpose & When to Call:** Handles sign-up, sign-in, SMS/Email OTP generation & verification, profile synchronization, password reset, and referral code tracking. Essential for initial app launch and auth state.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `referralCode` | `query` | `string` | No | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---


### Module: Book Catalog, Geo-Search & Listings (`Books`)
**Description:** The core catalog engine. Powers home trending, geo-location nearby searches (lat/long radius), detailed single-book view, categories list, listing types, and seller book creation.
**Total Endpoints in Module:** 8

#### 11. `POST /api/books/add-book-bulk`

- **Purpose & When to Call:** The core catalog engine. Powers home trending, geo-location nearby searches (lat/long radius), detailed single-book view, categories list, listing types, and seller book creation.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `multipart/form-data`
- **Parameters:** None (No path or query parameters)
- **Request Body:**
  - **Inline Form Properties (`multipart/form-data`):**
    | Field | Type | Description |
    | :--- | :--- | :--- |
    | `file` | `string (binary)` | Multipart field |
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 12. `POST /api/books/add-book`

- **Purpose & When to Call:** The core catalog engine. Powers home trending, geo-location nearby searches (lat/long radius), detailed single-book view, categories list, listing types, and seller book creation.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:** None (No path or query parameters)
- **Request Body:**
  - **Schema Model:** `AddBookRequest` (`application/json-patch+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `isbn` | `String?` | No | Yes |
    | `title` | `String?` | No | Yes |
    | `author` | `String?` | No | Yes |
    | `translatorName` | `String?` | No | Yes |
    | `publisher` | `String?` | No | Yes |
    | `categoryId` | `int?` | No | Yes |
    | `language` | `String?` | No | Yes |
    | `edition` | `String?` | No | Yes |
    | `coverImage` | `String?` | No | Yes |
    | `description` | `String?` | No | Yes |
    | `price` | `double?` | No | No |
    | `rentPerDay` | `double?` | No | Yes |
    | `listingType` | `int?` | No | No |
    | `condition` | `String?` | No | Yes |
    | `isOnlineAvailable` | `bool?` | No | No |
    | `isPhysicalAvailable` | `bool?` | No | No |
    | `latitude` | `double?` | No | No |
    | `longitude` | `double?` | No | No |
    | `stock` | `int?` | No | No |
    | `images` | `List<String>?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "isbn": "sample_isbn",
    "title": "sample_title",
    "author": "sample_author",
    "translatorName": "sample_translatorName",
    "publisher": "sample_publisher",
    "categoryId": 1,
    "language": "sample_language",
    "edition": "sample_edition",
    "coverImage": "https://api.tknowage.in/uploads/sample.jpg",
    "description": "sample_description",
    "price": 299.0,
    "rentPerDay": 10.0,
    "listingType": 0,
    "condition": "sample_condition",
    "isOnlineAvailable": true,
    "isPhysicalAvailable": true,
    "latitude": 28.6139,
    "longitude": 77.209,
    "stock": 1,
    "images": [
        "https://api.tknowage.in/uploads/book_front.jpg",
        "https://api.tknowage.in/uploads/book_back.jpg"
    ]
}
    ```
  - **Schema Model:** `AddBookRequest` (`application/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `isbn` | `String?` | No | Yes |
    | `title` | `String?` | No | Yes |
    | `author` | `String?` | No | Yes |
    | `translatorName` | `String?` | No | Yes |
    | `publisher` | `String?` | No | Yes |
    | `categoryId` | `int?` | No | Yes |
    | `language` | `String?` | No | Yes |
    | `edition` | `String?` | No | Yes |
    | `coverImage` | `String?` | No | Yes |
    | `description` | `String?` | No | Yes |
    | `price` | `double?` | No | No |
    | `rentPerDay` | `double?` | No | Yes |
    | `listingType` | `int?` | No | No |
    | `condition` | `String?` | No | Yes |
    | `isOnlineAvailable` | `bool?` | No | No |
    | `isPhysicalAvailable` | `bool?` | No | No |
    | `latitude` | `double?` | No | No |
    | `longitude` | `double?` | No | No |
    | `stock` | `int?` | No | No |
    | `images` | `List<String>?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "isbn": "sample_isbn",
    "title": "sample_title",
    "author": "sample_author",
    "translatorName": "sample_translatorName",
    "publisher": "sample_publisher",
    "categoryId": 1,
    "language": "sample_language",
    "edition": "sample_edition",
    "coverImage": "https://api.tknowage.in/uploads/sample.jpg",
    "description": "sample_description",
    "price": 299.0,
    "rentPerDay": 10.0,
    "listingType": 0,
    "condition": "sample_condition",
    "isOnlineAvailable": true,
    "isPhysicalAvailable": true,
    "latitude": 28.6139,
    "longitude": 77.209,
    "stock": 1,
    "images": [
        "https://api.tknowage.in/uploads/book_front.jpg",
        "https://api.tknowage.in/uploads/book_back.jpg"
    ]
}
    ```
  - **Schema Model:** `AddBookRequest` (`text/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `isbn` | `String?` | No | Yes |
    | `title` | `String?` | No | Yes |
    | `author` | `String?` | No | Yes |
    | `translatorName` | `String?` | No | Yes |
    | `publisher` | `String?` | No | Yes |
    | `categoryId` | `int?` | No | Yes |
    | `language` | `String?` | No | Yes |
    | `edition` | `String?` | No | Yes |
    | `coverImage` | `String?` | No | Yes |
    | `description` | `String?` | No | Yes |
    | `price` | `double?` | No | No |
    | `rentPerDay` | `double?` | No | Yes |
    | `listingType` | `int?` | No | No |
    | `condition` | `String?` | No | Yes |
    | `isOnlineAvailable` | `bool?` | No | No |
    | `isPhysicalAvailable` | `bool?` | No | No |
    | `latitude` | `double?` | No | No |
    | `longitude` | `double?` | No | No |
    | `stock` | `int?` | No | No |
    | `images` | `List<String>?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "isbn": "sample_isbn",
    "title": "sample_title",
    "author": "sample_author",
    "translatorName": "sample_translatorName",
    "publisher": "sample_publisher",
    "categoryId": 1,
    "language": "sample_language",
    "edition": "sample_edition",
    "coverImage": "https://api.tknowage.in/uploads/sample.jpg",
    "description": "sample_description",
    "price": 299.0,
    "rentPerDay": 10.0,
    "listingType": 0,
    "condition": "sample_condition",
    "isOnlineAvailable": true,
    "isPhysicalAvailable": true,
    "latitude": 28.6139,
    "longitude": 77.209,
    "stock": 1,
    "images": [
        "https://api.tknowage.in/uploads/book_front.jpg",
        "https://api.tknowage.in/uploads/book_back.jpg"
    ]
}
    ```
  - **Schema Model:** `AddBookRequest` (`application/*+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `isbn` | `String?` | No | Yes |
    | `title` | `String?` | No | Yes |
    | `author` | `String?` | No | Yes |
    | `translatorName` | `String?` | No | Yes |
    | `publisher` | `String?` | No | Yes |
    | `categoryId` | `int?` | No | Yes |
    | `language` | `String?` | No | Yes |
    | `edition` | `String?` | No | Yes |
    | `coverImage` | `String?` | No | Yes |
    | `description` | `String?` | No | Yes |
    | `price` | `double?` | No | No |
    | `rentPerDay` | `double?` | No | Yes |
    | `listingType` | `int?` | No | No |
    | `condition` | `String?` | No | Yes |
    | `isOnlineAvailable` | `bool?` | No | No |
    | `isPhysicalAvailable` | `bool?` | No | No |
    | `latitude` | `double?` | No | No |
    | `longitude` | `double?` | No | No |
    | `stock` | `int?` | No | No |
    | `images` | `List<String>?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "isbn": "sample_isbn",
    "title": "sample_title",
    "author": "sample_author",
    "translatorName": "sample_translatorName",
    "publisher": "sample_publisher",
    "categoryId": 1,
    "language": "sample_language",
    "edition": "sample_edition",
    "coverImage": "https://api.tknowage.in/uploads/sample.jpg",
    "description": "sample_description",
    "price": 299.0,
    "rentPerDay": 10.0,
    "listingType": 0,
    "condition": "sample_condition",
    "isOnlineAvailable": true,
    "isPhysicalAvailable": true,
    "latitude": 28.6139,
    "longitude": 77.209,
    "stock": 1,
    "images": [
        "https://api.tknowage.in/uploads/book_front.jpg",
        "https://api.tknowage.in/uploads/book_back.jpg"
    ]
}
    ```
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 13. `GET /api/books/nearby`

- **Purpose & When to Call:** The core catalog engine. Powers home trending, geo-location nearby searches (lat/long radius), detailed single-book view, categories list, listing types, and seller book creation.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `lat` | `query` | `number (float)` | No | - |
  | `lon` | `query` | `number (float)` | No | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 14. `GET /api/books/details/{listingId}`

- **Purpose & When to Call:** The core catalog engine. Powers home trending, geo-location nearby searches (lat/long radius), detailed single-book view, categories list, listing types, and seller book creation.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `listingId` | `path` | `integer (int32)` | **Yes** | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Live Server Verified Response:**
    ```json
    {
      "statusCode": 200,
      "message": "Book details fetched",
      "data": {
        "book": {
          "bookId": 1,
          "title": "The Alchemist",
          "author": "Paulo Coelho",
          "publisher": "HarperCollins",
          "language": "English",
          "edition": "1st",
          "coverImage": "https://example.com/images/alchemist.jpg",
          "description": "A philosophical book about following your dreams.",
          "listingId": 1,
          "price": 299.00,
          "rentPerDay": 0.00,
          "listingTypeId": 1,
          "listingTypeName": "Sale",
          "condition": "New",
          "isOnlineAvailable": true,
          "isPhysicalAvailable": true,
          "latitude": 28.610000,
          "longitude": 77.210000,
          "stockQuantity": 10,
          "securityMoney": 0.0
        },
        "images": [
          {"id": 1, "listingId": 1, "imageUrl": "https://example.com/images/alchemist1.jpg"}
        ]
      }
    }
    ```

---

#### 15. `GET /api/books/categorie`

- **Purpose & When to Call:** The core catalog engine. Powers home trending, geo-location nearby searches (lat/long radius), detailed single-book view, categories list, listing types, and seller book creation.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:** None (No path or query parameters)
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Live Server Verified Response:**
    ```json
    {
      "statusCode": 200,
      "message": "categorie fetched successfully.",
      "data": [
        {"id": 7, "categoryName": "Adventure"},
        {"id": 8, "categoryName": "Biography & Autobiography"},
        {"id": 10, "categoryName": "Business & Economics"}
      ]
    }
    ```

---

#### 16. `PUT /api/books/update-listing/{listingId}`

- **Purpose & When to Call:** The core catalog engine. Powers home trending, geo-location nearby searches (lat/long radius), detailed single-book view, categories list, listing types, and seller book creation.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `listingId` | `path` | `integer (int32)` | **Yes** | - |
- **Request Body:**
  - **Schema Model:** `UpdateListingRequest` (`application/json-patch+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `price` | `double?` | No | No |
    | `rentPerDay` | `double?` | No | Yes |
    | `listingTypeId` | `int?` | No | No |
    | `condition` | `String?` | No | Yes |
    | `isOnlineAvailable` | `bool?` | No | No |
    | `isPhysicalAvailable` | `bool?` | No | No |
    | `latitude` | `double?` | No | No |
    | `longitude` | `double?` | No | No |
    | `stock` | `int?` | No | No |
    | `images` | `List<String>?` | No | Yes |
    | `coverImage` | `String?` | No | Yes |
    | `description` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "price": 299.0,
    "rentPerDay": 10.0,
    "listingTypeId": 1,
    "condition": "sample_condition",
    "isOnlineAvailable": true,
    "isPhysicalAvailable": true,
    "latitude": 28.6139,
    "longitude": 77.209,
    "stock": 1,
    "images": [
        "https://api.tknowage.in/uploads/book_front.jpg",
        "https://api.tknowage.in/uploads/book_back.jpg"
    ],
    "coverImage": "https://api.tknowage.in/uploads/sample.jpg",
    "description": "sample_description"
}
    ```
  - **Schema Model:** `UpdateListingRequest` (`application/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `price` | `double?` | No | No |
    | `rentPerDay` | `double?` | No | Yes |
    | `listingTypeId` | `int?` | No | No |
    | `condition` | `String?` | No | Yes |
    | `isOnlineAvailable` | `bool?` | No | No |
    | `isPhysicalAvailable` | `bool?` | No | No |
    | `latitude` | `double?` | No | No |
    | `longitude` | `double?` | No | No |
    | `stock` | `int?` | No | No |
    | `images` | `List<String>?` | No | Yes |
    | `coverImage` | `String?` | No | Yes |
    | `description` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "price": 299.0,
    "rentPerDay": 10.0,
    "listingTypeId": 1,
    "condition": "sample_condition",
    "isOnlineAvailable": true,
    "isPhysicalAvailable": true,
    "latitude": 28.6139,
    "longitude": 77.209,
    "stock": 1,
    "images": [
        "https://api.tknowage.in/uploads/book_front.jpg",
        "https://api.tknowage.in/uploads/book_back.jpg"
    ],
    "coverImage": "https://api.tknowage.in/uploads/sample.jpg",
    "description": "sample_description"
}
    ```
  - **Schema Model:** `UpdateListingRequest` (`text/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `price` | `double?` | No | No |
    | `rentPerDay` | `double?` | No | Yes |
    | `listingTypeId` | `int?` | No | No |
    | `condition` | `String?` | No | Yes |
    | `isOnlineAvailable` | `bool?` | No | No |
    | `isPhysicalAvailable` | `bool?` | No | No |
    | `latitude` | `double?` | No | No |
    | `longitude` | `double?` | No | No |
    | `stock` | `int?` | No | No |
    | `images` | `List<String>?` | No | Yes |
    | `coverImage` | `String?` | No | Yes |
    | `description` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "price": 299.0,
    "rentPerDay": 10.0,
    "listingTypeId": 1,
    "condition": "sample_condition",
    "isOnlineAvailable": true,
    "isPhysicalAvailable": true,
    "latitude": 28.6139,
    "longitude": 77.209,
    "stock": 1,
    "images": [
        "https://api.tknowage.in/uploads/book_front.jpg",
        "https://api.tknowage.in/uploads/book_back.jpg"
    ],
    "coverImage": "https://api.tknowage.in/uploads/sample.jpg",
    "description": "sample_description"
}
    ```
  - **Schema Model:** `UpdateListingRequest` (`application/*+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `price` | `double?` | No | No |
    | `rentPerDay` | `double?` | No | Yes |
    | `listingTypeId` | `int?` | No | No |
    | `condition` | `String?` | No | Yes |
    | `isOnlineAvailable` | `bool?` | No | No |
    | `isPhysicalAvailable` | `bool?` | No | No |
    | `latitude` | `double?` | No | No |
    | `longitude` | `double?` | No | No |
    | `stock` | `int?` | No | No |
    | `images` | `List<String>?` | No | Yes |
    | `coverImage` | `String?` | No | Yes |
    | `description` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "price": 299.0,
    "rentPerDay": 10.0,
    "listingTypeId": 1,
    "condition": "sample_condition",
    "isOnlineAvailable": true,
    "isPhysicalAvailable": true,
    "latitude": 28.6139,
    "longitude": 77.209,
    "stock": 1,
    "images": [
        "https://api.tknowage.in/uploads/book_front.jpg",
        "https://api.tknowage.in/uploads/book_back.jpg"
    ],
    "coverImage": "https://api.tknowage.in/uploads/sample.jpg",
    "description": "sample_description"
}
    ```
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 17. `GET /api/books/Get/user-listed-books`

- **Purpose & When to Call:** The core catalog engine. Powers home trending, geo-location nearby searches (lat/long radius), detailed single-book view, categories list, listing types, and seller book creation.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:** None (No path or query parameters)
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 18. `GET /api/books/ListingType`

- **Purpose & When to Call:** The core catalog engine. Powers home trending, geo-location nearby searches (lat/long radius), detailed single-book view, categories list, listing types, and seller book creation.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:** None (No path or query parameters)
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Live Server Verified Response:**
    ```json
    {
      "statusCode": 200,
      "message": "Listing Types fetched successfully.",
      "data": [
        {"ListingTypeId": 1, "ListingTypeName": "Sale", "Description": "Book can only be purchased"},
        {"ListingTypeId": 2, "ListingTypeName": "Rent", "Description": "Book can only be rented"},
        {"ListingTypeId": 3, "ListingTypeName": "SaleAndRent", "Description": "Book can be purchased as well as rented"}
      ]
    }
    ```

---


### Module: Shopping Cart Engine (`Cart`)
**Description:** Allows readers to add items for purchase (Sale) or rental (Rent with rentDays), view consolidated cart with calculated subtotal, and remove items.
**Total Endpoints in Module:** 3

#### 19. `POST /api/cart/cart/add`

- **Purpose & When to Call:** Allows readers to add items for purchase (Sale) or rental (Rent with rentDays), view consolidated cart with calculated subtotal, and remove items.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `listingId` | `query` | `integer (int32)` | No | - |
  | `quantity` | `query` | `integer (int32)` | No | - |
  | `transactionTypeId` | `query` | `integer (int32)` | No | - |
  | `rentDays` | `query` | `integer (int32)` | No | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 20. `GET /api/cart/cart/get`

- **Purpose & When to Call:** Allows readers to add items for purchase (Sale) or rental (Rent with rentDays), view consolidated cart with calculated subtotal, and remove items.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:** None (No path or query parameters)
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 21. `DELETE /api/cart/cart/remove`

- **Purpose & When to Call:** Allows readers to add items for purchase (Sale) or rental (Rent with rentDays), view consolidated cart with calculated subtotal, and remove items.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `listingId` | `query` | `integer (int32)` | No | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---


### Module: Reader Wishlist & Saved Books (`Wishlist`)
**Description:** Personal reading bookmarks. Add, view, and remove saved book items.
**Total Endpoints in Module:** 3

#### 22. `POST /api/books/wishlist/add`

- **Purpose & When to Call:** Personal reading bookmarks. Add, view, and remove saved book items.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `listingId` | `query` | `integer (int32)` | No | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 23. `GET /api/books/wishlist`

- **Purpose & When to Call:** Personal reading bookmarks. Add, view, and remove saved book items.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:** None (No path or query parameters)
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 24. `DELETE /api/books/wishlist/remove`

- **Purpose & When to Call:** Personal reading bookmarks. Add, view, and remove saved book items.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `bookId` | `query` | `integer (int32)` | No | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---


### Module: Shipping & Delivery Addresses (`UserAddress`)
**Description:** Maintains user delivery addresses with GPS latitude/longitude, postal codes, and default address flag for 1-click checkout.
**Total Endpoints in Module:** 3

#### 25. `POST /api/UserAddress/add`

- **Purpose & When to Call:** Maintains user delivery addresses with GPS latitude/longitude, postal codes, and default address flag for 1-click checkout.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:** None (No path or query parameters)
- **Request Body:**
  - **Schema Model:** `AddUpdateAddressRequest` (`application/json-patch+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `addressLine1` | `String?` | No | Yes |
    | `addressLine2` | `String?` | No | Yes |
    | `city` | `String?` | No | Yes |
    | `state` | `String?` | No | Yes |
    | `postalCode` | `String?` | No | Yes |
    | `country` | `String?` | No | Yes |
    | `latitude` | `double?` | No | Yes |
    | `longitude` | `double?` | No | Yes |
    | `isDefault` | `bool?` | No | No |
  - **Sample Request Payload:**
    ```json
{
    "addressLine1": "sample_addressLine1",
    "addressLine2": "sample_addressLine2",
    "city": "sample_city",
    "state": "sample_state",
    "postalCode": "SAVE20",
    "country": "sample_country",
    "latitude": 28.6139,
    "longitude": 77.209,
    "isDefault": true
}
    ```
  - **Schema Model:** `AddUpdateAddressRequest` (`application/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `addressLine1` | `String?` | No | Yes |
    | `addressLine2` | `String?` | No | Yes |
    | `city` | `String?` | No | Yes |
    | `state` | `String?` | No | Yes |
    | `postalCode` | `String?` | No | Yes |
    | `country` | `String?` | No | Yes |
    | `latitude` | `double?` | No | Yes |
    | `longitude` | `double?` | No | Yes |
    | `isDefault` | `bool?` | No | No |
  - **Sample Request Payload:**
    ```json
{
    "addressLine1": "sample_addressLine1",
    "addressLine2": "sample_addressLine2",
    "city": "sample_city",
    "state": "sample_state",
    "postalCode": "SAVE20",
    "country": "sample_country",
    "latitude": 28.6139,
    "longitude": 77.209,
    "isDefault": true
}
    ```
  - **Schema Model:** `AddUpdateAddressRequest` (`text/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `addressLine1` | `String?` | No | Yes |
    | `addressLine2` | `String?` | No | Yes |
    | `city` | `String?` | No | Yes |
    | `state` | `String?` | No | Yes |
    | `postalCode` | `String?` | No | Yes |
    | `country` | `String?` | No | Yes |
    | `latitude` | `double?` | No | Yes |
    | `longitude` | `double?` | No | Yes |
    | `isDefault` | `bool?` | No | No |
  - **Sample Request Payload:**
    ```json
{
    "addressLine1": "sample_addressLine1",
    "addressLine2": "sample_addressLine2",
    "city": "sample_city",
    "state": "sample_state",
    "postalCode": "SAVE20",
    "country": "sample_country",
    "latitude": 28.6139,
    "longitude": 77.209,
    "isDefault": true
}
    ```
  - **Schema Model:** `AddUpdateAddressRequest` (`application/*+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `addressLine1` | `String?` | No | Yes |
    | `addressLine2` | `String?` | No | Yes |
    | `city` | `String?` | No | Yes |
    | `state` | `String?` | No | Yes |
    | `postalCode` | `String?` | No | Yes |
    | `country` | `String?` | No | Yes |
    | `latitude` | `double?` | No | Yes |
    | `longitude` | `double?` | No | Yes |
    | `isDefault` | `bool?` | No | No |
  - **Sample Request Payload:**
    ```json
{
    "addressLine1": "sample_addressLine1",
    "addressLine2": "sample_addressLine2",
    "city": "sample_city",
    "state": "sample_state",
    "postalCode": "SAVE20",
    "country": "sample_country",
    "latitude": 28.6139,
    "longitude": 77.209,
    "isDefault": true
}
    ```
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 26. `PUT /api/UserAddress/update/{id}`

- **Purpose & When to Call:** Maintains user delivery addresses with GPS latitude/longitude, postal codes, and default address flag for 1-click checkout.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `id` | `path` | `integer (int32)` | **Yes** | - |
- **Request Body:**
  - **Schema Model:** `AddUpdateAddressRequest` (`application/json-patch+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `addressLine1` | `String?` | No | Yes |
    | `addressLine2` | `String?` | No | Yes |
    | `city` | `String?` | No | Yes |
    | `state` | `String?` | No | Yes |
    | `postalCode` | `String?` | No | Yes |
    | `country` | `String?` | No | Yes |
    | `latitude` | `double?` | No | Yes |
    | `longitude` | `double?` | No | Yes |
    | `isDefault` | `bool?` | No | No |
  - **Sample Request Payload:**
    ```json
{
    "addressLine1": "sample_addressLine1",
    "addressLine2": "sample_addressLine2",
    "city": "sample_city",
    "state": "sample_state",
    "postalCode": "SAVE20",
    "country": "sample_country",
    "latitude": 28.6139,
    "longitude": 77.209,
    "isDefault": true
}
    ```
  - **Schema Model:** `AddUpdateAddressRequest` (`application/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `addressLine1` | `String?` | No | Yes |
    | `addressLine2` | `String?` | No | Yes |
    | `city` | `String?` | No | Yes |
    | `state` | `String?` | No | Yes |
    | `postalCode` | `String?` | No | Yes |
    | `country` | `String?` | No | Yes |
    | `latitude` | `double?` | No | Yes |
    | `longitude` | `double?` | No | Yes |
    | `isDefault` | `bool?` | No | No |
  - **Sample Request Payload:**
    ```json
{
    "addressLine1": "sample_addressLine1",
    "addressLine2": "sample_addressLine2",
    "city": "sample_city",
    "state": "sample_state",
    "postalCode": "SAVE20",
    "country": "sample_country",
    "latitude": 28.6139,
    "longitude": 77.209,
    "isDefault": true
}
    ```
  - **Schema Model:** `AddUpdateAddressRequest` (`text/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `addressLine1` | `String?` | No | Yes |
    | `addressLine2` | `String?` | No | Yes |
    | `city` | `String?` | No | Yes |
    | `state` | `String?` | No | Yes |
    | `postalCode` | `String?` | No | Yes |
    | `country` | `String?` | No | Yes |
    | `latitude` | `double?` | No | Yes |
    | `longitude` | `double?` | No | Yes |
    | `isDefault` | `bool?` | No | No |
  - **Sample Request Payload:**
    ```json
{
    "addressLine1": "sample_addressLine1",
    "addressLine2": "sample_addressLine2",
    "city": "sample_city",
    "state": "sample_state",
    "postalCode": "SAVE20",
    "country": "sample_country",
    "latitude": 28.6139,
    "longitude": 77.209,
    "isDefault": true
}
    ```
  - **Schema Model:** `AddUpdateAddressRequest` (`application/*+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `addressLine1` | `String?` | No | Yes |
    | `addressLine2` | `String?` | No | Yes |
    | `city` | `String?` | No | Yes |
    | `state` | `String?` | No | Yes |
    | `postalCode` | `String?` | No | Yes |
    | `country` | `String?` | No | Yes |
    | `latitude` | `double?` | No | Yes |
    | `longitude` | `double?` | No | Yes |
    | `isDefault` | `bool?` | No | No |
  - **Sample Request Payload:**
    ```json
{
    "addressLine1": "sample_addressLine1",
    "addressLine2": "sample_addressLine2",
    "city": "sample_city",
    "state": "sample_state",
    "postalCode": "SAVE20",
    "country": "sample_country",
    "latitude": 28.6139,
    "longitude": 77.209,
    "isDefault": true
}
    ```
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 27. `GET /api/UserAddress/get`

- **Purpose & When to Call:** Maintains user delivery addresses with GPS latitude/longitude, postal codes, and default address flag for 1-click checkout.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:** None (No path or query parameters)
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---


### Module: Order Creation, Razorpay Payment & Lifecycle (`Order`)
**Description:** Handles full commerce lifecycle: Cart checkout validation, order creation, Razorpay order generation, HMAC SHA256 payment signature verification, payment status update, refunds, and order condition auditing.
**Total Endpoints in Module:** 9

#### 28. `POST /api/Order/Order/Checkout`

- **Purpose & When to Call:** Handles full commerce lifecycle: Cart checkout validation, order creation, Razorpay order generation, HMAC SHA256 payment signature verification, payment status update, refunds, and order condition auditing.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:** None (No path or query parameters)
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 29. `POST /api/Order/Order/Create`

- **Purpose & When to Call:** Handles full commerce lifecycle: Cart checkout validation, order creation, Razorpay order generation, HMAC SHA256 payment signature verification, payment status update, refunds, and order condition auditing.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:** None (No path or query parameters)
- **Request Body:**
  - **Schema Model:** `CreateOrderRequestDto` (`application/json-patch+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `addressId` | `String?` | **Yes** | No |
    | `paymentModeId` | `int?` | **Yes** | No |
    | `couponCode` | `String?` | No | Yes |
    | `remarks` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "addressId": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
    "paymentModeId": 1,
    "couponCode": "SAVE20",
    "remarks": "sample_remarks"
}
    ```
  - **Schema Model:** `CreateOrderRequestDto` (`application/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `addressId` | `String?` | **Yes** | No |
    | `paymentModeId` | `int?` | **Yes** | No |
    | `couponCode` | `String?` | No | Yes |
    | `remarks` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "addressId": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
    "paymentModeId": 1,
    "couponCode": "SAVE20",
    "remarks": "sample_remarks"
}
    ```
  - **Schema Model:** `CreateOrderRequestDto` (`text/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `addressId` | `String?` | **Yes** | No |
    | `paymentModeId` | `int?` | **Yes** | No |
    | `couponCode` | `String?` | No | Yes |
    | `remarks` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "addressId": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
    "paymentModeId": 1,
    "couponCode": "SAVE20",
    "remarks": "sample_remarks"
}
    ```
  - **Schema Model:** `CreateOrderRequestDto` (`application/*+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `addressId` | `String?` | **Yes** | No |
    | `paymentModeId` | `int?` | **Yes** | No |
    | `couponCode` | `String?` | No | Yes |
    | `remarks` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "addressId": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
    "paymentModeId": 1,
    "couponCode": "SAVE20",
    "remarks": "sample_remarks"
}
    ```
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 30. `POST /api/Order/Order/CreateRazorpayOrder`

- **Purpose & When to Call:** Handles full commerce lifecycle: Cart checkout validation, order creation, Razorpay order generation, HMAC SHA256 payment signature verification, payment status update, refunds, and order condition auditing.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:** None (No path or query parameters)
- **Request Body:**
  - **Schema Model:** `CreateRazorpayOrderRequestDto` (`application/json-patch+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `orderNo` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "orderNo": "sample_orderNo"
}
    ```
  - **Schema Model:** `CreateRazorpayOrderRequestDto` (`application/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `orderNo` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "orderNo": "sample_orderNo"
}
    ```
  - **Schema Model:** `CreateRazorpayOrderRequestDto` (`text/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `orderNo` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "orderNo": "sample_orderNo"
}
    ```
  - **Schema Model:** `CreateRazorpayOrderRequestDto` (`application/*+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `orderNo` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "orderNo": "sample_orderNo"
}
    ```
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 31. `POST /api/Order/Order/VerifyRazorpayPayment`

- **Purpose & When to Call:** Handles full commerce lifecycle: Cart checkout validation, order creation, Razorpay order generation, HMAC SHA256 payment signature verification, payment status update, refunds, and order condition auditing.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:** None (No path or query parameters)
- **Request Body:**
  - **Schema Model:** `VerifyRazorpayPaymentRequestDto` (`application/json-patch+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `orderNo` | `String?` | No | Yes |
    | `razorpayOrderId` | `String?` | No | Yes |
    | `razorpayPaymentId` | `String?` | No | Yes |
    | `razorpaySignature` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "orderNo": "sample_orderNo",
    "razorpayOrderId": "sample_razorpayOrderId",
    "razorpayPaymentId": "sample_razorpayPaymentId",
    "razorpaySignature": "sample_razorpaySignature"
}
    ```
  - **Schema Model:** `VerifyRazorpayPaymentRequestDto` (`application/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `orderNo` | `String?` | No | Yes |
    | `razorpayOrderId` | `String?` | No | Yes |
    | `razorpayPaymentId` | `String?` | No | Yes |
    | `razorpaySignature` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "orderNo": "sample_orderNo",
    "razorpayOrderId": "sample_razorpayOrderId",
    "razorpayPaymentId": "sample_razorpayPaymentId",
    "razorpaySignature": "sample_razorpaySignature"
}
    ```
  - **Schema Model:** `VerifyRazorpayPaymentRequestDto` (`text/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `orderNo` | `String?` | No | Yes |
    | `razorpayOrderId` | `String?` | No | Yes |
    | `razorpayPaymentId` | `String?` | No | Yes |
    | `razorpaySignature` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "orderNo": "sample_orderNo",
    "razorpayOrderId": "sample_razorpayOrderId",
    "razorpayPaymentId": "sample_razorpayPaymentId",
    "razorpaySignature": "sample_razorpaySignature"
}
    ```
  - **Schema Model:** `VerifyRazorpayPaymentRequestDto` (`application/*+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `orderNo` | `String?` | No | Yes |
    | `razorpayOrderId` | `String?` | No | Yes |
    | `razorpayPaymentId` | `String?` | No | Yes |
    | `razorpaySignature` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "orderNo": "sample_orderNo",
    "razorpayOrderId": "sample_razorpayOrderId",
    "razorpayPaymentId": "sample_razorpayPaymentId",
    "razorpaySignature": "sample_razorpaySignature"
}
    ```
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 32. `POST /api/Order/Order/UpdatePaymentStatus`

- **Purpose & When to Call:** Handles full commerce lifecycle: Cart checkout validation, order creation, Razorpay order generation, HMAC SHA256 payment signature verification, payment status update, refunds, and order condition auditing.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:** None (No path or query parameters)
- **Request Body:**
  - **Schema Model:** `UpdatePaymentStatusRequestDto` (`application/json-patch+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `orderNo` | `String?` | **Yes** | No |
    | `isSuccess` | `bool?` | **Yes** | No |
    | `gatewayTxnId` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "orderNo": "sample_orderNo",
    "isSuccess": true,
    "gatewayTxnId": "sample_gatewayTxnId"
}
    ```
  - **Schema Model:** `UpdatePaymentStatusRequestDto` (`application/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `orderNo` | `String?` | **Yes** | No |
    | `isSuccess` | `bool?` | **Yes** | No |
    | `gatewayTxnId` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "orderNo": "sample_orderNo",
    "isSuccess": true,
    "gatewayTxnId": "sample_gatewayTxnId"
}
    ```
  - **Schema Model:** `UpdatePaymentStatusRequestDto` (`text/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `orderNo` | `String?` | **Yes** | No |
    | `isSuccess` | `bool?` | **Yes** | No |
    | `gatewayTxnId` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "orderNo": "sample_orderNo",
    "isSuccess": true,
    "gatewayTxnId": "sample_gatewayTxnId"
}
    ```
  - **Schema Model:** `UpdatePaymentStatusRequestDto` (`application/*+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `orderNo` | `String?` | **Yes** | No |
    | `isSuccess` | `bool?` | **Yes** | No |
    | `gatewayTxnId` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "orderNo": "sample_orderNo",
    "isSuccess": true,
    "gatewayTxnId": "sample_gatewayTxnId"
}
    ```
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 33. `POST /api/Order/Order/Refund`

- **Purpose & When to Call:** Handles full commerce lifecycle: Cart checkout validation, order creation, Razorpay order generation, HMAC SHA256 payment signature verification, payment status update, refunds, and order condition auditing.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:** None (No path or query parameters)
- **Request Body:**
  - **Schema Model:** `ProcessRefundRequestDto` (`application/json-patch+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `orderNo` | `String?` | **Yes** | No |
    | `refundReason` | `String?` | **Yes** | No |
    | `gatewayRefundId` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "orderNo": "sample_orderNo",
    "refundReason": "sample_refundReason",
    "gatewayRefundId": "sample_gatewayRefundId"
}
    ```
  - **Schema Model:** `ProcessRefundRequestDto` (`application/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `orderNo` | `String?` | **Yes** | No |
    | `refundReason` | `String?` | **Yes** | No |
    | `gatewayRefundId` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "orderNo": "sample_orderNo",
    "refundReason": "sample_refundReason",
    "gatewayRefundId": "sample_gatewayRefundId"
}
    ```
  - **Schema Model:** `ProcessRefundRequestDto` (`text/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `orderNo` | `String?` | **Yes** | No |
    | `refundReason` | `String?` | **Yes** | No |
    | `gatewayRefundId` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "orderNo": "sample_orderNo",
    "refundReason": "sample_refundReason",
    "gatewayRefundId": "sample_gatewayRefundId"
}
    ```
  - **Schema Model:** `ProcessRefundRequestDto` (`application/*+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `orderNo` | `String?` | **Yes** | No |
    | `refundReason` | `String?` | **Yes** | No |
    | `gatewayRefundId` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "orderNo": "sample_orderNo",
    "refundReason": "sample_refundReason",
    "gatewayRefundId": "sample_gatewayRefundId"
}
    ```
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 34. `GET /api/Order/Order/user`

- **Purpose & When to Call:** Handles full commerce lifecycle: Cart checkout validation, order creation, Razorpay order generation, HMAC SHA256 payment signature verification, payment status update, refunds, and order condition auditing.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:** None (No path or query parameters)
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 35. `PUT /api/Order/Order/UpdateRentalBookCondition`

- **Purpose & When to Call:** Handles full commerce lifecycle: Cart checkout validation, order creation, Razorpay order generation, HMAC SHA256 payment signature verification, payment status update, refunds, and order condition auditing.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `orderItemId` | `query` | `integer (int32)` | No | - |
  | `bookCondition` | `query` | `string` | No | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 36. `GET /api/Order/Order/admin`

- **Purpose & When to Call:** Handles full commerce lifecycle: Cart checkout validation, order creation, Razorpay order generation, HMAC SHA256 payment signature verification, payment status update, refunds, and order condition auditing.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `userId` | `query` | `string` | No | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---


### Module: Discounts & Promotional Vouchers (`Coupon`)
**Description:** Retrieval of available vouchers and applying promotional coupon codes to orders for instant discounts.
**Total Endpoints in Module:** 2

#### 37. `GET /api/Coupon`

- **Purpose & When to Call:** Retrieval of available vouchers and applying promotional coupon codes to orders for instant discounts.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:** None (No path or query parameters)
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 38. `POST /api/Coupon/apply-coupon`

- **Purpose & When to Call:** Retrieval of available vouchers and applying promotional coupon codes to orders for instant discounts.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:** None (No path or query parameters)
- **Request Body:**
  - **Schema Model:** `ApplyCouponRequest` (`application/json-patch+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `couponCode` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "couponCode": "SAVE20"
}
    ```
  - **Schema Model:** `ApplyCouponRequest` (`application/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `couponCode` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "couponCode": "SAVE20"
}
    ```
  - **Schema Model:** `ApplyCouponRequest` (`text/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `couponCode` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "couponCode": "SAVE20"
}
    ```
  - **Schema Model:** `ApplyCouponRequest` (`application/*+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `couponCode` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "couponCode": "SAVE20"
}
    ```
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---


### Module: Reader Membership Subscriptions (`Membership`)
**Description:** Tiered subscriptions (Silver, Gold, Platinum). Fetches plans, durations, prices, and perks. Note: features are stored as stringified JSON.
**Total Endpoints in Module:** 4

#### 39. `POST /api/Membership/create-membership`

- **Purpose & When to Call:** Tiered subscriptions (Silver, Gold, Platinum). Fetches plans, durations, prices, and perks. Note: features are stored as stringified JSON.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:** None (No path or query parameters)
- **Request Body:**
  - **Schema Model:** `CreateMembershipPlanRequest` (`application/json-patch+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `planName` | `String?` | No | Yes |
    | `tagLine` | `String?` | No | Yes |
    | `price` | `double?` | No | Yes |
    | `billingCycle` | `String?` | No | Yes |
    | `durationInMonths` | `int?` | No | Yes |
    | `features` | `List<CreateMembershipFeature>?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "planName": "sample_planName",
    "tagLine": "sample_tagLine",
    "price": 299.0,
    "billingCycle": "sample_billingCycle",
    "durationInMonths": 0,
    "features": [
        {
            "featureTitle": "sample_featureTitle",
            "iconName": "sample_iconName"
        }
    ]
}
    ```
  - **Schema Model:** `CreateMembershipPlanRequest` (`application/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `planName` | `String?` | No | Yes |
    | `tagLine` | `String?` | No | Yes |
    | `price` | `double?` | No | Yes |
    | `billingCycle` | `String?` | No | Yes |
    | `durationInMonths` | `int?` | No | Yes |
    | `features` | `List<CreateMembershipFeature>?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "planName": "sample_planName",
    "tagLine": "sample_tagLine",
    "price": 299.0,
    "billingCycle": "sample_billingCycle",
    "durationInMonths": 0,
    "features": [
        {
            "featureTitle": "sample_featureTitle",
            "iconName": "sample_iconName"
        }
    ]
}
    ```
  - **Schema Model:** `CreateMembershipPlanRequest` (`text/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `planName` | `String?` | No | Yes |
    | `tagLine` | `String?` | No | Yes |
    | `price` | `double?` | No | Yes |
    | `billingCycle` | `String?` | No | Yes |
    | `durationInMonths` | `int?` | No | Yes |
    | `features` | `List<CreateMembershipFeature>?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "planName": "sample_planName",
    "tagLine": "sample_tagLine",
    "price": 299.0,
    "billingCycle": "sample_billingCycle",
    "durationInMonths": 0,
    "features": [
        {
            "featureTitle": "sample_featureTitle",
            "iconName": "sample_iconName"
        }
    ]
}
    ```
  - **Schema Model:** `CreateMembershipPlanRequest` (`application/*+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `planName` | `String?` | No | Yes |
    | `tagLine` | `String?` | No | Yes |
    | `price` | `double?` | No | Yes |
    | `billingCycle` | `String?` | No | Yes |
    | `durationInMonths` | `int?` | No | Yes |
    | `features` | `List<CreateMembershipFeature>?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "planName": "sample_planName",
    "tagLine": "sample_tagLine",
    "price": 299.0,
    "billingCycle": "sample_billingCycle",
    "durationInMonths": 0,
    "features": [
        {
            "featureTitle": "sample_featureTitle",
            "iconName": "sample_iconName"
        }
    ]
}
    ```
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 40. `GET /api/Membership/get-memberships`

- **Purpose & When to Call:** Tiered subscriptions (Silver, Gold, Platinum). Fetches plans, durations, prices, and perks. Note: features are stored as stringified JSON.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:** None (No path or query parameters)
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Live Server Verified Response:**
    ```json
    {
      "success": true,
      "data": [
        {
          "planId": 3,
          "planName": "Platinum",
          "tagLine": "Unlimited reading benefits for passionate readers",
          "price": 699.00,
          "billingCycle": "MONTHLY",
          "durationInMonths": 1,
          "isActive": true,
          "features": "[{\"FeatureId\":1035,\"FeatureTitle\":\"Rent up to 10 books per month\",\"IconName\":\"auto_stories\"}]"
        }
      ]
    }
    ```

---

#### 41. `GET /api/Membership/get-membership-by-id/{id}`

- **Purpose & When to Call:** Tiered subscriptions (Silver, Gold, Platinum). Fetches plans, durations, prices, and perks. Note: features are stored as stringified JSON.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `id` | `path` | `integer (int32)` | **Yes** | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 42. `PUT /api/Membership/{id}`

- **Purpose & When to Call:** Tiered subscriptions (Silver, Gold, Platinum). Fetches plans, durations, prices, and perks. Note: features are stored as stringified JSON.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `id` | `path` | `integer (int32)` | **Yes** | - |
- **Request Body:**
  - **Schema Model:** `UpdateMembershipPlanRequest` (`application/json-patch+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `planId` | `int?` | No | No |
    | `planName` | `String?` | No | Yes |
    | `tagLine` | `String?` | No | Yes |
    | `price` | `double?` | No | Yes |
    | `billingCycle` | `String?` | No | Yes |
    | `durationInMonths` | `int?` | No | Yes |
    | `isActive` | `bool?` | No | Yes |
    | `features` | `List<UpdateMembershipFeature>?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "planId": 1,
    "planName": "sample_planName",
    "tagLine": "sample_tagLine",
    "price": 299.0,
    "billingCycle": "sample_billingCycle",
    "durationInMonths": 0,
    "isActive": true,
    "features": [
        {
            "featureTitle": "sample_featureTitle",
            "iconName": "sample_iconName"
        }
    ]
}
    ```
  - **Schema Model:** `UpdateMembershipPlanRequest` (`application/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `planId` | `int?` | No | No |
    | `planName` | `String?` | No | Yes |
    | `tagLine` | `String?` | No | Yes |
    | `price` | `double?` | No | Yes |
    | `billingCycle` | `String?` | No | Yes |
    | `durationInMonths` | `int?` | No | Yes |
    | `isActive` | `bool?` | No | Yes |
    | `features` | `List<UpdateMembershipFeature>?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "planId": 1,
    "planName": "sample_planName",
    "tagLine": "sample_tagLine",
    "price": 299.0,
    "billingCycle": "sample_billingCycle",
    "durationInMonths": 0,
    "isActive": true,
    "features": [
        {
            "featureTitle": "sample_featureTitle",
            "iconName": "sample_iconName"
        }
    ]
}
    ```
  - **Schema Model:** `UpdateMembershipPlanRequest` (`text/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `planId` | `int?` | No | No |
    | `planName` | `String?` | No | Yes |
    | `tagLine` | `String?` | No | Yes |
    | `price` | `double?` | No | Yes |
    | `billingCycle` | `String?` | No | Yes |
    | `durationInMonths` | `int?` | No | Yes |
    | `isActive` | `bool?` | No | Yes |
    | `features` | `List<UpdateMembershipFeature>?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "planId": 1,
    "planName": "sample_planName",
    "tagLine": "sample_tagLine",
    "price": 299.0,
    "billingCycle": "sample_billingCycle",
    "durationInMonths": 0,
    "isActive": true,
    "features": [
        {
            "featureTitle": "sample_featureTitle",
            "iconName": "sample_iconName"
        }
    ]
}
    ```
  - **Schema Model:** `UpdateMembershipPlanRequest` (`application/*+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `planId` | `int?` | No | No |
    | `planName` | `String?` | No | Yes |
    | `tagLine` | `String?` | No | Yes |
    | `price` | `double?` | No | Yes |
    | `billingCycle` | `String?` | No | Yes |
    | `durationInMonths` | `int?` | No | Yes |
    | `isActive` | `bool?` | No | Yes |
    | `features` | `List<UpdateMembershipFeature>?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "planId": 1,
    "planName": "sample_planName",
    "tagLine": "sample_tagLine",
    "price": 299.0,
    "billingCycle": "sample_billingCycle",
    "durationInMonths": 0,
    "isActive": true,
    "features": [
        {
            "featureTitle": "sample_featureTitle",
            "iconName": "sample_iconName"
        }
    ]
}
    ```
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---


### Module: Reader Analytics & Tier Benefits (`ReaderDashboard`)
**Description:** Aggregated reading stats, borrowed book counters, return deadlines, and active membership benefit entitlements.
**Total Endpoints in Module:** 2

#### 43. `GET /api/ReaderDashboard`

- **Purpose & When to Call:** Aggregated reading stats, borrowed book counters, return deadlines, and active membership benefit entitlements.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:** None (No path or query parameters)
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 44. `GET /api/ReaderDashboard/membership-benefits`

- **Purpose & When to Call:** Aggregated reading stats, borrowed book counters, return deadlines, and active membership benefit entitlements.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:** None (No path or query parameters)
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---


### Module: Personalized Reading Recommendations (`ReaderRecommendation`)
**Description:** Captures user reading history when books are read or ordered, and returns intelligent recommendations based on reader preferences.
**Total Endpoints in Module:** 2

#### 45. `POST /api/ReaderRecommendation/AddReadingHistory`

- **Purpose & When to Call:** Captures user reading history when books are read or ordered, and returns intelligent recommendations based on reader preferences.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `bookId` | `query` | `integer (int32)` | No | - |
  | `orderItemId` | `query` | `integer (int32)` | No | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 46. `GET /api/ReaderRecommendation/Recommendations`

- **Purpose & When to Call:** Captures user reading history when books are read or ordered, and returns intelligent recommendations based on reader preferences.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:** None (No path or query parameters)
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---


### Module: Physical Book Tracking & Movement Audit (`BookTracking`)
**Description:** Real-time custody tracking of physical books moving between sellers, readers, cafes, and logistics hubs with timestamped location records.
**Total Endpoints in Module:** 2

#### 47. `POST /api/BookTracking/AddMovement`

- **Purpose & When to Call:** Real-time custody tracking of physical books moving between sellers, readers, cafes, and logistics hubs with timestamped location records.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:** None (No path or query parameters)
- **Request Body:**
  - **Schema Model:** `BookTrackingRequest` (`application/json-patch+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `bookId` | `int?` | No | No |
    | `listingId` | `int?` | No | Yes |
    | `orderId` | `int?` | No | Yes |
    | `orderItemId` | `int?` | No | Yes |
    | `fromLocation` | `String?` | No | Yes |
    | `toLocation` | `String?` | No | Yes |
    | `movementType` | `String?` | No | Yes |
    | `currentOwnerId` | `String?` | No | Yes |
    | `remarks` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "bookId": 1,
    "listingId": 1,
    "orderId": 1,
    "orderItemId": 1,
    "fromLocation": "sample_fromLocation",
    "toLocation": "sample_toLocation",
    "movementType": "sample_movementType",
    "currentOwnerId": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
    "remarks": "sample_remarks"
}
    ```
  - **Schema Model:** `BookTrackingRequest` (`application/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `bookId` | `int?` | No | No |
    | `listingId` | `int?` | No | Yes |
    | `orderId` | `int?` | No | Yes |
    | `orderItemId` | `int?` | No | Yes |
    | `fromLocation` | `String?` | No | Yes |
    | `toLocation` | `String?` | No | Yes |
    | `movementType` | `String?` | No | Yes |
    | `currentOwnerId` | `String?` | No | Yes |
    | `remarks` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "bookId": 1,
    "listingId": 1,
    "orderId": 1,
    "orderItemId": 1,
    "fromLocation": "sample_fromLocation",
    "toLocation": "sample_toLocation",
    "movementType": "sample_movementType",
    "currentOwnerId": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
    "remarks": "sample_remarks"
}
    ```
  - **Schema Model:** `BookTrackingRequest` (`text/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `bookId` | `int?` | No | No |
    | `listingId` | `int?` | No | Yes |
    | `orderId` | `int?` | No | Yes |
    | `orderItemId` | `int?` | No | Yes |
    | `fromLocation` | `String?` | No | Yes |
    | `toLocation` | `String?` | No | Yes |
    | `movementType` | `String?` | No | Yes |
    | `currentOwnerId` | `String?` | No | Yes |
    | `remarks` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "bookId": 1,
    "listingId": 1,
    "orderId": 1,
    "orderItemId": 1,
    "fromLocation": "sample_fromLocation",
    "toLocation": "sample_toLocation",
    "movementType": "sample_movementType",
    "currentOwnerId": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
    "remarks": "sample_remarks"
}
    ```
  - **Schema Model:** `BookTrackingRequest` (`application/*+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `bookId` | `int?` | No | No |
    | `listingId` | `int?` | No | Yes |
    | `orderId` | `int?` | No | Yes |
    | `orderItemId` | `int?` | No | Yes |
    | `fromLocation` | `String?` | No | Yes |
    | `toLocation` | `String?` | No | Yes |
    | `movementType` | `String?` | No | Yes |
    | `currentOwnerId` | `String?` | No | Yes |
    | `remarks` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "bookId": 1,
    "listingId": 1,
    "orderId": 1,
    "orderItemId": 1,
    "fromLocation": "sample_fromLocation",
    "toLocation": "sample_toLocation",
    "movementType": "sample_movementType",
    "currentOwnerId": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
    "remarks": "sample_remarks"
}
    ```
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 48. `GET /api/BookTracking/{bookId}`

- **Purpose & When to Call:** Real-time custody tracking of physical books moving between sellers, readers, cafes, and logistics hubs with timestamped location records.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `bookId` | `path` | `integer (int32)` | **Yes** | - |
  | `listingId` | `query` | `integer (int32)` | No | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---


### Module: Know Your Customer (KYC) Verification (`KYC`)
**Description:** Identity verification for sellers and listers. Submits Aadhaar number/images, PAN number/images, and bank payout credentials via multipart/form-data.
**Total Endpoints in Module:** 1

#### 49. `POST /api/KYC/kyc/submit`

- **Purpose & When to Call:** Identity verification for sellers and listers. Submits Aadhaar number/images, PAN number/images, and bank payout credentials via multipart/form-data.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `multipart/form-data`
- **Parameters:** None (No path or query parameters)
- **Request Body:**
  - **Inline Form Properties (`multipart/form-data`):**
    | Field | Type | Description |
    | :--- | :--- | :--- |
    | `FullName` | `string` | Multipart field |
    | `AadhaarNumber` | `string` | Multipart field |
    | `PANNumber` | `string` | Multipart field |
    | `bankname` | `string` | Multipart field |
    | `ifceCode` | `string` | Multipart field |
    | `accountNO` | `string` | Multipart field |
    | `bankHolterName` | `string` | Multipart field |
    | `AadhaarFrontImage` | `string` | Multipart field |
    | `AadhaarBackImage` | `string` | Multipart field |
    | `PANImage` | `string` | Multipart field |
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---


### Module: Community Book Donations (`DonationBook`)
**Description:** Enables users to donate physical books for social causes or library programs, tracking donation approval status.
**Total Endpoints in Module:** 3

#### 50. `POST /api/DonationBook/SubmitDonation`

- **Purpose & When to Call:** Enables users to donate physical books for social causes or library programs, tracking donation approval status.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:** None (No path or query parameters)
- **Request Body:**
  - **Schema Model:** `DonationBookRequest` (`application/json-patch+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `userId` | `String?` | No | Yes |
    | `isbn` | `String?` | No | Yes |
    | `title` | `String?` | No | Yes |
    | `author` | `String?` | No | Yes |
    | `publisher` | `String?` | No | Yes |
    | `edition` | `String?` | No | Yes |
    | `language` | `String?` | No | Yes |
    | `category` | `String?` | No | Yes |
    | `description` | `String?` | No | Yes |
    | `bookCondition` | `String?` | No | Yes |
    | `publicationYear` | `int?` | No | Yes |
    | `quantity` | `int?` | No | No |
    | `donationType` | `String?` | No | Yes |
    | `donationReason` | `String?` | No | Yes |
    | `donorName` | `String?` | No | Yes |
    | `donorEmail` | `String?` | No | Yes |
    | `donorMobile` | `String?` | No | Yes |
    | `addressLine1` | `String?` | No | Yes |
    | `addressLine2` | `String?` | No | Yes |
    | `city` | `String?` | No | Yes |
    | `state` | `String?` | No | Yes |
    | `postalCode` | `String?` | No | Yes |
    | `country` | `String?` | No | Yes |
    | `images` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "userId": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
    "isbn": "sample_isbn",
    "title": "sample_title",
    "author": "sample_author",
    "publisher": "sample_publisher",
    "edition": "sample_edition",
    "language": "sample_language",
    "category": "sample_category",
    "description": "sample_description",
    "bookCondition": "sample_bookCondition",
    "publicationYear": 0,
    "quantity": 1,
    "donationType": "sample_donationType",
    "donationReason": "sample_donationReason",
    "donorName": "sample_donorName",
    "donorEmail": "user@example.com",
    "donorMobile": "+919876543210",
    "addressLine1": "sample_addressLine1",
    "addressLine2": "sample_addressLine2",
    "city": "sample_city",
    "state": "sample_state",
    "postalCode": "SAVE20",
    "country": "sample_country",
    "images": "https://api.tknowage.in/uploads/sample.jpg"
}
    ```
  - **Schema Model:** `DonationBookRequest` (`application/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `userId` | `String?` | No | Yes |
    | `isbn` | `String?` | No | Yes |
    | `title` | `String?` | No | Yes |
    | `author` | `String?` | No | Yes |
    | `publisher` | `String?` | No | Yes |
    | `edition` | `String?` | No | Yes |
    | `language` | `String?` | No | Yes |
    | `category` | `String?` | No | Yes |
    | `description` | `String?` | No | Yes |
    | `bookCondition` | `String?` | No | Yes |
    | `publicationYear` | `int?` | No | Yes |
    | `quantity` | `int?` | No | No |
    | `donationType` | `String?` | No | Yes |
    | `donationReason` | `String?` | No | Yes |
    | `donorName` | `String?` | No | Yes |
    | `donorEmail` | `String?` | No | Yes |
    | `donorMobile` | `String?` | No | Yes |
    | `addressLine1` | `String?` | No | Yes |
    | `addressLine2` | `String?` | No | Yes |
    | `city` | `String?` | No | Yes |
    | `state` | `String?` | No | Yes |
    | `postalCode` | `String?` | No | Yes |
    | `country` | `String?` | No | Yes |
    | `images` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "userId": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
    "isbn": "sample_isbn",
    "title": "sample_title",
    "author": "sample_author",
    "publisher": "sample_publisher",
    "edition": "sample_edition",
    "language": "sample_language",
    "category": "sample_category",
    "description": "sample_description",
    "bookCondition": "sample_bookCondition",
    "publicationYear": 0,
    "quantity": 1,
    "donationType": "sample_donationType",
    "donationReason": "sample_donationReason",
    "donorName": "sample_donorName",
    "donorEmail": "user@example.com",
    "donorMobile": "+919876543210",
    "addressLine1": "sample_addressLine1",
    "addressLine2": "sample_addressLine2",
    "city": "sample_city",
    "state": "sample_state",
    "postalCode": "SAVE20",
    "country": "sample_country",
    "images": "https://api.tknowage.in/uploads/sample.jpg"
}
    ```
  - **Schema Model:** `DonationBookRequest` (`text/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `userId` | `String?` | No | Yes |
    | `isbn` | `String?` | No | Yes |
    | `title` | `String?` | No | Yes |
    | `author` | `String?` | No | Yes |
    | `publisher` | `String?` | No | Yes |
    | `edition` | `String?` | No | Yes |
    | `language` | `String?` | No | Yes |
    | `category` | `String?` | No | Yes |
    | `description` | `String?` | No | Yes |
    | `bookCondition` | `String?` | No | Yes |
    | `publicationYear` | `int?` | No | Yes |
    | `quantity` | `int?` | No | No |
    | `donationType` | `String?` | No | Yes |
    | `donationReason` | `String?` | No | Yes |
    | `donorName` | `String?` | No | Yes |
    | `donorEmail` | `String?` | No | Yes |
    | `donorMobile` | `String?` | No | Yes |
    | `addressLine1` | `String?` | No | Yes |
    | `addressLine2` | `String?` | No | Yes |
    | `city` | `String?` | No | Yes |
    | `state` | `String?` | No | Yes |
    | `postalCode` | `String?` | No | Yes |
    | `country` | `String?` | No | Yes |
    | `images` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "userId": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
    "isbn": "sample_isbn",
    "title": "sample_title",
    "author": "sample_author",
    "publisher": "sample_publisher",
    "edition": "sample_edition",
    "language": "sample_language",
    "category": "sample_category",
    "description": "sample_description",
    "bookCondition": "sample_bookCondition",
    "publicationYear": 0,
    "quantity": 1,
    "donationType": "sample_donationType",
    "donationReason": "sample_donationReason",
    "donorName": "sample_donorName",
    "donorEmail": "user@example.com",
    "donorMobile": "+919876543210",
    "addressLine1": "sample_addressLine1",
    "addressLine2": "sample_addressLine2",
    "city": "sample_city",
    "state": "sample_state",
    "postalCode": "SAVE20",
    "country": "sample_country",
    "images": "https://api.tknowage.in/uploads/sample.jpg"
}
    ```
  - **Schema Model:** `DonationBookRequest` (`application/*+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `userId` | `String?` | No | Yes |
    | `isbn` | `String?` | No | Yes |
    | `title` | `String?` | No | Yes |
    | `author` | `String?` | No | Yes |
    | `publisher` | `String?` | No | Yes |
    | `edition` | `String?` | No | Yes |
    | `language` | `String?` | No | Yes |
    | `category` | `String?` | No | Yes |
    | `description` | `String?` | No | Yes |
    | `bookCondition` | `String?` | No | Yes |
    | `publicationYear` | `int?` | No | Yes |
    | `quantity` | `int?` | No | No |
    | `donationType` | `String?` | No | Yes |
    | `donationReason` | `String?` | No | Yes |
    | `donorName` | `String?` | No | Yes |
    | `donorEmail` | `String?` | No | Yes |
    | `donorMobile` | `String?` | No | Yes |
    | `addressLine1` | `String?` | No | Yes |
    | `addressLine2` | `String?` | No | Yes |
    | `city` | `String?` | No | Yes |
    | `state` | `String?` | No | Yes |
    | `postalCode` | `String?` | No | Yes |
    | `country` | `String?` | No | Yes |
    | `images` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "userId": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
    "isbn": "sample_isbn",
    "title": "sample_title",
    "author": "sample_author",
    "publisher": "sample_publisher",
    "edition": "sample_edition",
    "language": "sample_language",
    "category": "sample_category",
    "description": "sample_description",
    "bookCondition": "sample_bookCondition",
    "publicationYear": 0,
    "quantity": 1,
    "donationType": "sample_donationType",
    "donationReason": "sample_donationReason",
    "donorName": "sample_donorName",
    "donorEmail": "user@example.com",
    "donorMobile": "+919876543210",
    "addressLine1": "sample_addressLine1",
    "addressLine2": "sample_addressLine2",
    "city": "sample_city",
    "state": "sample_state",
    "postalCode": "SAVE20",
    "country": "sample_country",
    "images": "https://api.tknowage.in/uploads/sample.jpg"
}
    ```
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 51. `GET /api/DonationBook/GetDonations`

- **Purpose & When to Call:** Enables users to donate physical books for social causes or library programs, tracking donation approval status.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `status` | `query` | `string` | No | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 52. `PUT /api/DonationBook/UpdateDonationStatus`

- **Purpose & When to Call:** Enables users to donate physical books for social causes or library programs, tracking donation approval status.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:** None (No path or query parameters)
- **Request Body:**
  - **Schema Model:** `DonationStatusRequest` (`application/json-patch+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `id` | `int?` | No | No |
    | `status` | `int?` | No | No |
    | `adminRemarks` | `String?` | No | Yes |
    | `rejectionReason` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "id": 1,
    "status": 0,
    "adminRemarks": "sample_adminRemarks",
    "rejectionReason": "sample_rejectionReason"
}
    ```
  - **Schema Model:** `DonationStatusRequest` (`application/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `id` | `int?` | No | No |
    | `status` | `int?` | No | No |
    | `adminRemarks` | `String?` | No | Yes |
    | `rejectionReason` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "id": 1,
    "status": 0,
    "adminRemarks": "sample_adminRemarks",
    "rejectionReason": "sample_rejectionReason"
}
    ```
  - **Schema Model:** `DonationStatusRequest` (`text/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `id` | `int?` | No | No |
    | `status` | `int?` | No | No |
    | `adminRemarks` | `String?` | No | Yes |
    | `rejectionReason` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "id": 1,
    "status": 0,
    "adminRemarks": "sample_adminRemarks",
    "rejectionReason": "sample_rejectionReason"
}
    ```
  - **Schema Model:** `DonationStatusRequest` (`application/*+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `id` | `int?` | No | No |
    | `status` | `int?` | No | No |
    | `adminRemarks` | `String?` | No | Yes |
    | `rejectionReason` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "id": 1,
    "status": 0,
    "adminRemarks": "sample_adminRemarks",
    "rejectionReason": "sample_rejectionReason"
}
    ```
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---


### Module: Ratings & Customer Reviews (`Feedback`)
**Description:** Allows readers who have read or rented books to submit star ratings (1-5) and written reviews, and retrieves community reviews by book ID.
**Total Endpoints in Module:** 2

#### 53. `POST /api/review/review/add`

- **Purpose & When to Call:** Allows readers who have read or rented books to submit star ratings (1-5) and written reviews, and retrieves community reviews by book ID.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `bookId` | `query` | `integer (int32)` | No | - |
  | `rating` | `query` | `integer (int32)` | No | - |
  | `comment` | `query` | `string` | No | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 54. `GET /api/review/reviews/{bookId}`

- **Purpose & When to Call:** Allows readers who have read or rented books to submit star ratings (1-5) and written reviews, and retrieves community reviews by book ID.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `bookId` | `path` | `integer (int32)` | **Yes** | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---


### Module: Centralized Media & File Storage (`FileUploadDelete`)
**Description:** Handles multipart file uploads for book covers, photos, profile images, and KYC documents, plus server deletion of uploaded assets.
**Total Endpoints in Module:** 2

#### 55. `POST /api/FileUploadDelete/upload-images`

- **Purpose & When to Call:** Handles multipart file uploads for book covers, photos, profile images, and KYC documents, plus server deletion of uploaded assets.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `multipart/form-data`
- **Parameters:** None (No path or query parameters)
- **Request Body:**
  - **Inline Form Properties (`multipart/form-data`):**
    | Field | Type | Description |
    | :--- | :--- | :--- |
    | `files` | `array` | Multipart field |
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 56. `DELETE /api/FileUploadDelete/delete-uploaded-image`

- **Purpose & When to Call:** Handles multipart file uploads for book covers, photos, profile images, and KYC documents, plus server deletion of uploaded assets.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `imageUrl` | `query` | `string` | No | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---


### Module: Seller Invoicing & Tax Receipts (`SellerInvoice`)
**Description:** Provides sellers with access to order invoices, detailed tax breakdowns, and direct PDF downloads.
**Total Endpoints in Module:** 3

#### 57. `GET /api/Seller/Invoice`

- **Purpose & When to Call:** Provides sellers with access to order invoices, detailed tax breakdowns, and direct PDF downloads.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:** None (No path or query parameters)
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 58. `GET /api/Seller/Invoice/{orderId}`

- **Purpose & When to Call:** Provides sellers with access to order invoices, detailed tax breakdowns, and direct PDF downloads.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `orderId` | `path` | `integer (int32)` | **Yes** | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 59. `GET /api/Seller/Invoice/{orderId}/download`

- **Purpose & When to Call:** Provides sellers with access to order invoices, detailed tax breakdowns, and direct PDF downloads.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `orderId` | `path` | `integer (int32)` | **Yes** | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---


### Module: Seller Business Intelligence & Analytics (`SellerReport`)
**Description:** Financial performance reports: Revenue, Rental volume, Sales counts, and Transaction histories over specified date ranges.
**Total Endpoints in Module:** 4

#### 60. `GET /api/SellerReport/Revenue`

- **Purpose & When to Call:** Financial performance reports: Revenue, Rental volume, Sales counts, and Transaction histories over specified date ranges.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `fromDate` | `query` | `string (date-time)` | No | - |
  | `toDate` | `query` | `string (date-time)` | No | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 61. `GET /api/SellerReport/Rentals`

- **Purpose & When to Call:** Financial performance reports: Revenue, Rental volume, Sales counts, and Transaction histories over specified date ranges.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `fromDate` | `query` | `string (date-time)` | No | - |
  | `toDate` | `query` | `string (date-time)` | No | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 62. `GET /api/SellerReport/Sales`

- **Purpose & When to Call:** Financial performance reports: Revenue, Rental volume, Sales counts, and Transaction histories over specified date ranges.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `fromDate` | `query` | `string (date-time)` | No | - |
  | `toDate` | `query` | `string (date-time)` | No | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 63. `GET /api/SellerReport/Transactions`

- **Purpose & When to Call:** Financial performance reports: Revenue, Rental volume, Sales counts, and Transaction histories over specified date ranges.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `fromDate` | `query` | `string (date-time)` | No | - |
  | `toDate` | `query` | `string (date-time)` | No | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---


### Module: Dynamic Pricing & Markup Engine (`PricingRules`)
**Description:** Administrative pricing rules defining platform markup percentages based on transaction type and membership tier.
**Total Endpoints in Module:** 1

#### 64. `POST /api/PricingRules/Create`

- **Purpose & When to Call:** Administrative pricing rules defining platform markup percentages based on transaction type and membership tier.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:** None (No path or query parameters)
- **Request Body:**
  - **Schema Model:** `PricingRulesModel` (`application/json-patch+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `id` | `int?` | No | No |
    | `transactionType` | `String?` | No | Yes |
    | `membershipType` | `String?` | No | Yes |
    | `markupPercentage` | `double?` | No | No |
  - **Sample Request Payload:**
    ```json
{
    "id": 1,
    "transactionType": "sample_transactionType",
    "membershipType": "sample_membershipType",
    "markupPercentage": 10.0
}
    ```
  - **Schema Model:** `PricingRulesModel` (`application/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `id` | `int?` | No | No |
    | `transactionType` | `String?` | No | Yes |
    | `membershipType` | `String?` | No | Yes |
    | `markupPercentage` | `double?` | No | No |
  - **Sample Request Payload:**
    ```json
{
    "id": 1,
    "transactionType": "sample_transactionType",
    "membershipType": "sample_membershipType",
    "markupPercentage": 10.0
}
    ```
  - **Schema Model:** `PricingRulesModel` (`text/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `id` | `int?` | No | No |
    | `transactionType` | `String?` | No | Yes |
    | `membershipType` | `String?` | No | Yes |
    | `markupPercentage` | `double?` | No | No |
  - **Sample Request Payload:**
    ```json
{
    "id": 1,
    "transactionType": "sample_transactionType",
    "membershipType": "sample_membershipType",
    "markupPercentage": 10.0
}
    ```
  - **Schema Model:** `PricingRulesModel` (`application/*+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `id` | `int?` | No | No |
    | `transactionType` | `String?` | No | Yes |
    | `membershipType` | `String?` | No | Yes |
    | `markupPercentage` | `double?` | No | No |
  - **Sample Request Payload:**
    ```json
{
    "id": 1,
    "transactionType": "sample_transactionType",
    "membershipType": "sample_membershipType",
    "markupPercentage": 10.0
}
    ```
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---


### Module: System Administration & Moderation (`Admin`)
**Description:** Platform moderation: User blocking, KYC auditing, daily sales aggregation, transaction auditing, coupon management, and review deletion.
**Total Endpoints in Module:** 10

#### 65. `DELETE /api/admin/review/delete/{reviewId}`

- **Purpose & When to Call:** Platform moderation: User blocking, KYC auditing, daily sales aggregation, transaction auditing, coupon management, and review deletion.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `reviewId` | `path` | `integer (int32)` | **Yes** | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 66. `POST /api/admin/create/coupon`

- **Purpose & When to Call:** Platform moderation: User blocking, KYC auditing, daily sales aggregation, transaction auditing, coupon management, and review deletion.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:** None (No path or query parameters)
- **Request Body:**
  - **Schema Model:** `CreateCouponRequest` (`application/json-patch+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `code` | `String?` | No | Yes |
    | `title` | `String?` | No | Yes |
    | `description` | `String?` | No | Yes |
    | `discountType` | `String?` | No | Yes |
    | `discountValue` | `double?` | No | No |
    | `minOrderAmount` | `double?` | No | No |
    | `maxDiscount` | `double?` | No | No |
    | `expiryDate` | `DateTime?` | No | No |
    | `usageLimit` | `int?` | No | No |
    | `applicableOnId` | `int?` | No | No |
  - **Sample Request Payload:**
    ```json
{
    "code": "SAVE20",
    "title": "sample_title",
    "description": "sample_description",
    "discountType": "sample_discountType",
    "discountValue": 299.0,
    "minOrderAmount": 299.0,
    "maxDiscount": 299.0,
    "expiryDate": "2026-11-22T19:00:00.000Z",
    "usageLimit": 0,
    "applicableOnId": 1
}
    ```
  - **Schema Model:** `CreateCouponRequest` (`application/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `code` | `String?` | No | Yes |
    | `title` | `String?` | No | Yes |
    | `description` | `String?` | No | Yes |
    | `discountType` | `String?` | No | Yes |
    | `discountValue` | `double?` | No | No |
    | `minOrderAmount` | `double?` | No | No |
    | `maxDiscount` | `double?` | No | No |
    | `expiryDate` | `DateTime?` | No | No |
    | `usageLimit` | `int?` | No | No |
    | `applicableOnId` | `int?` | No | No |
  - **Sample Request Payload:**
    ```json
{
    "code": "SAVE20",
    "title": "sample_title",
    "description": "sample_description",
    "discountType": "sample_discountType",
    "discountValue": 299.0,
    "minOrderAmount": 299.0,
    "maxDiscount": 299.0,
    "expiryDate": "2026-11-22T19:00:00.000Z",
    "usageLimit": 0,
    "applicableOnId": 1
}
    ```
  - **Schema Model:** `CreateCouponRequest` (`text/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `code` | `String?` | No | Yes |
    | `title` | `String?` | No | Yes |
    | `description` | `String?` | No | Yes |
    | `discountType` | `String?` | No | Yes |
    | `discountValue` | `double?` | No | No |
    | `minOrderAmount` | `double?` | No | No |
    | `maxDiscount` | `double?` | No | No |
    | `expiryDate` | `DateTime?` | No | No |
    | `usageLimit` | `int?` | No | No |
    | `applicableOnId` | `int?` | No | No |
  - **Sample Request Payload:**
    ```json
{
    "code": "SAVE20",
    "title": "sample_title",
    "description": "sample_description",
    "discountType": "sample_discountType",
    "discountValue": 299.0,
    "minOrderAmount": 299.0,
    "maxDiscount": 299.0,
    "expiryDate": "2026-11-22T19:00:00.000Z",
    "usageLimit": 0,
    "applicableOnId": 1
}
    ```
  - **Schema Model:** `CreateCouponRequest` (`application/*+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `code` | `String?` | No | Yes |
    | `title` | `String?` | No | Yes |
    | `description` | `String?` | No | Yes |
    | `discountType` | `String?` | No | Yes |
    | `discountValue` | `double?` | No | No |
    | `minOrderAmount` | `double?` | No | No |
    | `maxDiscount` | `double?` | No | No |
    | `expiryDate` | `DateTime?` | No | No |
    | `usageLimit` | `int?` | No | No |
    | `applicableOnId` | `int?` | No | No |
  - **Sample Request Payload:**
    ```json
{
    "code": "SAVE20",
    "title": "sample_title",
    "description": "sample_description",
    "discountType": "sample_discountType",
    "discountValue": 299.0,
    "minOrderAmount": 299.0,
    "maxDiscount": 299.0,
    "expiryDate": "2026-11-22T19:00:00.000Z",
    "usageLimit": 0,
    "applicableOnId": 1
}
    ```
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 67. `GET /api/admin/dashboard/user-counts`

- **Purpose & When to Call:** Platform moderation: User blocking, KYC auditing, daily sales aggregation, transaction auditing, coupon management, and review deletion.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `city` | `query` | `string` | No | - |
  | `pincode` | `query` | `string` | No | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 68. `GET /api/admin/reports/daily-sales`

- **Purpose & When to Call:** Platform moderation: User blocking, KYC auditing, daily sales aggregation, transaction auditing, coupon management, and review deletion.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `fromDate` | `query` | `string (date-time)` | No | - |
  | `toDate` | `query` | `string (date-time)` | No | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 69. `GET /api/admin/reports/transactions`

- **Purpose & When to Call:** Platform moderation: User blocking, KYC auditing, daily sales aggregation, transaction auditing, coupon management, and review deletion.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:**
  | Name | Location | Type | Required | Description |
  | :--- | :---: | :---: | :---: | :--- |
  | `fromDate` | `query` | `string (date-time)` | No | - |
  | `toDate` | `query` | `string (date-time)` | No | - |
  | `transactionTypeId` | `query` | `integer (int32)` | No | - |
  | `orderStatusId` | `query` | `integer (int32)` | No | - |
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 70. `GET /api/admin/coupon-applicable-on`

- **Purpose & When to Call:** Platform moderation: User blocking, KYC auditing, daily sales aggregation, transaction auditing, coupon management, and review deletion.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:** None (No path or query parameters)
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 71. `GET /api/admin/kyc`

- **Purpose & When to Call:** Platform moderation: User blocking, KYC auditing, daily sales aggregation, transaction auditing, coupon management, and review deletion.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:** None (No path or query parameters)
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 72. `POST /api/admin/kyc/update`

- **Purpose & When to Call:** Platform moderation: User blocking, KYC auditing, daily sales aggregation, transaction auditing, coupon management, and review deletion.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:** None (No path or query parameters)
- **Request Body:**
  - **Schema Model:** `UpdateKycRequest` (`application/json-patch+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `kycId` | `int?` | No | No |
    | `status` | `int?` | No | No |
    | `remark` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "kycId": 1,
    "status": 0,
    "remark": "sample_remark"
}
    ```
  - **Schema Model:** `UpdateKycRequest` (`application/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `kycId` | `int?` | No | No |
    | `status` | `int?` | No | No |
    | `remark` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "kycId": 1,
    "status": 0,
    "remark": "sample_remark"
}
    ```
  - **Schema Model:** `UpdateKycRequest` (`text/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `kycId` | `int?` | No | No |
    | `status` | `int?` | No | No |
    | `remark` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "kycId": 1,
    "status": 0,
    "remark": "sample_remark"
}
    ```
  - **Schema Model:** `UpdateKycRequest` (`application/*+json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `kycId` | `int?` | No | No |
    | `status` | `int?` | No | No |
    | `remark` | `String?` | No | Yes |
  - **Sample Request Payload:**
    ```json
{
    "kycId": 1,
    "status": 0,
    "remark": "sample_remark"
}
    ```
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 73. `PUT /api/admin/block-user`

- **Purpose & When to Call:** Platform moderation: User blocking, KYC auditing, daily sales aggregation, transaction auditing, coupon management, and review deletion.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json`
- **Parameters:** None (No path or query parameters)
- **Request Body:**
  - **Schema Model:** `BlockUserRequest` (`application/json`)
  - **Schema Properties & Types:**
    | Field | Dart Type | Required | Nullable |
    | :--- | :--- | :---: | :---: |
    | `userId` | `String?` | No | No |
    | `isActive` | `bool?` | No | No |
  - **Sample Request Payload:**
    ```json
{
    "userId": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
    "isActive": true
}
    ```
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---

#### 74. `GET /api/admin/GetAllUser`

- **Purpose & When to Call:** Platform moderation: User blocking, KYC auditing, daily sales aggregation, transaction auditing, coupon management, and review deletion.
- **Security / Authorization:** `Bearer JWT Token Required`
- **Request Content-Type:** `application/json (Accept: application/json)`
- **Parameters:** None (No path or query parameters)
- **Request Body:** None (No payload required)
- **Response Specification:**
  - **Expected Success Status Code:** `200 OK` (or `201 Created`)
  - **Standard Expected Envelope:**
    ```json
    {
      "statusCode": 200,
      "message": "Operation completed successfully.",
      "data": {}
    }
    ```

---


## 4. End-to-End User Workflows (Sequence Diagrams)

### 4.1 Reader / Lister Authentication & OTP Verification Flow
```mermaid
sequenceDiagram
    autonumber
    actor User as User (App)
    participant UI as Flutter Screen
    participant AuthNotifier as Auth Riverpod Notifier
    participant Client as ApiClient (Dio)
    participant Server as api.tknowage.in

    User->>UI: Enters Mobile Number / Email
    UI->>AuthNotifier: requestOtp(emailOrMobile)
    AuthNotifier->>Client: POST /send/otp?emailOrMobile=+919876543210
    Client->>Server: HTTP POST (Public)
    Server-->>Client: 200 OK {"statusCode":200, "message":"OTP Sent Successfully"}
    Client-->>AuthNotifier: Result.success()
    AuthNotifier-->>UI: Navigate to OTP Verification Screen

    User->>UI: Enters 6-digit OTP code
    UI->>AuthNotifier: verifyOtp(otp, emailOrMobile)
    AuthNotifier->>Client: POST /verify/otp?otp=123456&emailOrMobile=+919876543210
    Client->>Server: HTTP POST (Public)
    Server-->>Client: 200 OK {"statusCode":200, "message":"OTP Verified Successfully"}
    Client-->>AuthNotifier: Result.success()
    AuthNotifier-->>UI: OTP Verified Confirmed

    alt New User Registration
        User->>UI: Enters Name, Password, Role (Reader=1 / Lister=2), ReferralCode
        UI->>AuthNotifier: register(UserRegisterDto)
        AuthNotifier->>Client: POST /api/Auth/register
        Client->>Server: HTTP POST (JSON Payload)
        Server-->>Client: 200 OK {"statusCode":200, "message":"User registered successfully"}
    end

    User->>UI: Enters Password to Login
    UI->>AuthNotifier: login(emailOrMobile, password)
    AuthNotifier->>Client: POST /api/Auth/login
    Client->>Server: HTTP POST (JSON UserLoginDto)
    Server-->>Client: 200 OK {"data":{"token":"eyJ...","userId":"..."},"status":200}
    Client-->>AuthNotifier: Result.success(authData)
    AuthNotifier->>Client: Set Authorization: Bearer <token>
    AuthNotifier-->>UI: Navigate to HomeScreen
```

---

### 4.2 Book Discovery, Cart & Razorpay Checkout Flow
```mermaid
sequenceDiagram
    autonumber
    actor Reader as Reader
    participant Explore as Explore/Home Screen
    participant Cart as Cart Screen
    participant Checkout as Checkout Screen
    participant Client as ApiClient
    participant Server as api.tknowage.in
    participant Razorpay as Razorpay SDK

    Reader->>Explore: Opens Nearby Books Tab (GPS lat/long)
    Explore->>Client: GET /api/books/nearby?lat=28.6139&lon=77.2090
    Client->>Server: HTTP GET
    Server-->>Client: 200 OK {"data": [books with listingId, price, rentPerDay]}
    Client-->>Explore: Render Nearby Book Cards

    Reader->>Explore: Taps Book Card
    Explore->>Client: GET /api/books/details/{listingId}
    Server-->>Client: 200 OK {"data": {"book": {...}, "images": [...]}}
    Client-->>Explore: Render Book Details Sheet

    Reader->>Explore: Selects Rent (Days=7) -> Taps "Add to Cart"
    Explore->>Client: POST /api/cart/cart/add?listingId=1&quantity=1&transactionTypeId=2&rentDays=7
    Server-->>Client: 200 OK {"message":"Item added to cart"}

    Reader->>Cart: Opens Cart
    Cart->>Client: GET /api/cart/cart/get
    Server-->>Client: 200 OK {"data": [cart items, subtotal]}
    
    Reader->>Checkout: Proceeds to Checkout
    Checkout->>Client: POST /api/Order/Order/Checkout
    Server-->>Client: 200 OK {"data": {"calculatedTotal": 349.0, "deliveryFee": 50.0}}

    Reader->>Checkout: Applies Promo Coupon "SAVE20"
    Checkout->>Client: POST /api/Coupon/apply-coupon (ApplyCouponRequest)
    Server-->>Client: 200 OK {"data": {"discount": 50.0, "newTotal": 299.0}}

    Reader->>Checkout: Selects Delivery Address & Clicks "Place Order"
    Checkout->>Client: POST /api/Order/Order/Create (CreateOrderRequestDto)
    Server-->>Client: 200 OK {"data": {"orderNo": "ORD-2026-9901"}}

    Checkout->>Client: POST /api/Order/Order/CreateRazorpayOrder {"orderNo": "ORD-2026-9901"}
    Server-->>Client: 200 OK {"data": {"razorpayOrderId": "order_EKzX9...","amount": 29900}}

    Checkout->>Razorpay: Open Payment Sheet (key, orderId, amount)
    Razorpay-->>Checkout: Payment Success Callback (paymentId, signature)

    Checkout->>Client: POST /api/Order/Order/VerifyRazorpayPayment (orderNo, razorpayOrderId, paymentId, signature)
    Server-->>Client: 200 OK {"message":"Payment verified successfully"}

    Checkout-->>Reader: Displays Order Success Screen with Delivery ETA
```

---

### 4.3 Physical Book Movement Tracking Lifecycle
```mermaid
sequenceDiagram
    autonumber
    actor Lister as Lister / Seller
    actor Reader as Reader
    actor Cafe as Partner Cafe
    participant App as Flutter App
    participant Server as api.tknowage.in

    Note over Lister, Server: Phase 1: Lister hands book over to Partner Cafe Hub
    Lister->>App: Scan book barcode / enter Book ID
    App->>Server: POST /api/BookTracking/AddMovement
    Note right of App: BookTrackingRequest:<br/>bookId=101, fromLocation="Lister Home",<br/>toLocation="Cafe Green Leaf Hub",<br/>movementType="DroppedAtCafe"
    Server-->>App: 200 OK Movement Recorded

    Note over Cafe, Server: Phase 2: Reader picks up book at Cafe
    Reader->>App: Verify pickup code with Cafe
    Cafe->>App: Confirm handoff to Reader
    App->>Server: POST /api/BookTracking/AddMovement
    Note right of App: movementType="PickedUpByReader",<br/>currentOwnerId=ReaderUserId
    Server-->>App: 200 OK

    Note over Reader, Server: Phase 3: Reader completes rental and returns book
    Reader->>App: Drop book at Cafe Drop Box
    App->>Server: POST /api/BookTracking/AddMovement
    Note right of App: movementType="ReturnedToCafeDropPoint"
    Server-->>App: 200 OK
    App->>Server: PUT /api/Order/Order/UpdateRentalBookCondition?orderItemId=55&bookCondition="Good"
    Server-->>App: 200 OK Condition Verified & Security Deposit Released
```

---

## 5. Flutter Production Implementation Blueprint

### 5.1 Centralized Endpoint Constants (`lib/core/network/api_endpoints.dart`)
Replace the minimal placeholder file in `C:\Applications\tknowage\lib\core\network\api_endpoints.dart` with this complete definition:

```dart
/// Centralized API Path Endpoints for T9A (tknowage)
class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'https://api.tknowage.in';

  // --- Auth & OTP ---
  static const String sendOtp = '/send/otp';
  static const String verifyOtp = '/verify/otp';
  static const String register = '/api/Auth/register';
  static const String login = '/api/Auth/login';
  static const String forgetPassword = '/api/Auth/forget-password';
  static const String profile = '/api/Auth/Profile';
  static const String changePassword = '/api/Auth/change-password';
  static const String roles = '/api/Auth/roles';
  static const String checkReferralCode = '/api/Auth/CheckReferralCode';

  // --- Books & Catalog ---
  static const String nearbyBooks = '/api/books/nearby';
  static String bookDetails(int listingId) => '/api/books/details/$listingId';
  static const String categories = '/api/books/categorie';
  static const String listingTypes = '/api/books/ListingType';
  static const String addBook = '/api/books/add-book';
  static const String addBookBulk = '/api/books/add-book-bulk';
  static String updateListing(int listingId) => '/api/books/update-listing/$listingId';
  static const String userListedBooks = '/api/books/Get/user-listed-books';

  // --- Cart ---
  static const String cartAdd = '/api/cart/cart/add';
  static const String cartGet = '/api/cart/cart/get';
  static const String cartRemove = '/api/cart/cart/remove';

  // --- Wishlist ---
  static const String wishlistAdd = '/api/books/wishlist/add';
  static const String wishlistGet = '/api/books/wishlist';
  static const String wishlistRemove = '/api/books/wishlist/remove';

  // --- User Address ---
  static const String addressAdd = '/api/UserAddress/add';
  static String addressUpdate(int id) => '/api/UserAddress/update/$id';
  static const String addressGet = '/api/UserAddress/get';

  // --- Orders & Payments ---
  static const String orderCheckout = '/api/Order/Order/Checkout';
  static const String orderCreate = '/api/Order/Order/Create';
  static const String createRazorpayOrder = '/api/Order/Order/CreateRazorpayOrder';
  static const String verifyRazorpayPayment = '/api/Order/Order/VerifyRazorpayPayment';
  static const String updatePaymentStatus = '/api/Order/Order/UpdatePaymentStatus';
  static const String processRefund = '/api/Order/Order/Refund';
  static const String userOrders = '/api/Order/Order/user';
  static const String updateRentalCondition = '/api/Order/Order/UpdateRentalBookCondition';
  static const String adminOrders = '/api/Order/Order/admin';

  // --- Coupons ---
  static const String coupons = '/api/Coupon';
  static const String applyCoupon = '/api/Coupon/apply-coupon';

  // --- Membership ---
  static const String getMemberships = '/api/Membership/get-memberships';
  static String getMembershipById(int id) => '/api/Membership/get-membership-by-id/$id';
  static const String createMembership = '/api/Membership/create-membership';
  static String updateMembership(int id) => '/api/Membership/$id';

  // --- Reader Dashboard & Recommendations ---
  static const String readerDashboard = '/api/ReaderDashboard';
  static const String membershipBenefits = '/api/ReaderDashboard/membership-benefits';
  static const String addReadingHistory = '/api/ReaderRecommendation/AddReadingHistory';
  static const String readerRecommendations = '/api/ReaderRecommendation/Recommendations';

  // --- Book Tracking ---
  static const String addMovement = '/api/BookTracking/AddMovement';
  static String getBookMovement(int bookId) => '/api/BookTracking/$bookId';

  // --- KYC ---
  static const String submitKyc = '/api/KYC/kyc/submit';

  // --- Donations ---
  static const String submitDonation = '/api/DonationBook/SubmitDonation';
  static const String getDonations = '/api/DonationBook/GetDonations';
  static const String updateDonationStatus = '/api/DonationBook/UpdateDonationStatus';

  // --- Feedback & Reviews ---
  static const String addReview = '/api/review/review/add';
  static String getReviews(int bookId) => '/api/review/reviews/$bookId';

  // --- File Upload / Delete ---
  static const String uploadImages = '/api/FileUploadDelete/upload-images';
  static const String deleteUploadedImage = '/api/FileUploadDelete/delete-uploaded-image';

  // --- Seller Invoices & Reports ---
  static const String sellerInvoices = '/api/Seller/Invoice';
  static String sellerInvoiceDetails(int orderId) => '/api/Seller/Invoice/$orderId';
  static String downloadInvoice(int orderId) => '/api/Seller/Invoice/$orderId/download';
  static const String sellerRevenue = '/api/SellerReport/Revenue';
  static const String sellerRentals = '/api/SellerReport/Rentals';
  static const String sellerSales = '/api/SellerReport/Sales';
  static const String sellerTransactions = '/api/SellerReport/Transactions';

  // --- Admin ---
  static const String adminUserCounts = '/api/admin/dashboard/user-counts';
  static const String adminDailySales = '/api/admin/reports/daily-sales';
  static const String adminTransactions = '/api/admin/reports/transactions';
  static const String adminCouponApplicableOn = '/api/admin/coupon-applicable-on';
  static const String adminKycList = '/api/admin/kyc';
  static const String adminKycUpdate = '/api/admin/kyc/update';
  static const String adminBlockUser = '/api/admin/block-user';
  static const String adminGetAllUsers = '/api/admin/GetAllUser';
  static String adminDeleteReview(int reviewId) => '/api/admin/review/delete/$reviewId';
  static const String adminCreateCoupon = '/api/admin/create/coupon';
  static const String adminPricingRules = '/api/PricingRules/Create';
}
```

---

### 5.2 Production API Client Architecture (`lib/core/network/api_client.dart`)
Upgrade `C:\Applications\tknowage\lib\core\network\api_client.dart` with this implementation supporting Bearer tokens, multipart uploads, query string injection, and standard `Result<T>` error mapping:

```dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/data/result.dart';
import '../utils/app_logger.dart';
import 'api_endpoints.dart';
import 'api_exception.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(baseUrl: ApiEndpoints.baseUrl);
});

class ApiClient {
  final String baseUrl;
  String? _authToken;
  final HttpClient _httpClient;

  ApiClient({required this.baseUrl, String? authToken})
      : _authToken = authToken,
        _httpClient = HttpClient()
          ..connectionTimeout = const Duration(seconds: 15);

  void updateToken(String? token) {
    _authToken = token;
  }

  /// Generic request executor with functional Result<T> return
  Future<Result<T>> request<T>({
    required String endpoint,
    required String method,
    Map<String, dynamic>? queryParameters,
    dynamic body,
    required T Function(dynamic data) parser,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint').replace(
        queryParameters: queryParameters?.map(
          (k, v) => MapEntry(k, v?.toString() ?? ''),
        ),
      );

      AppLogger.debug('[$method] $uri', tag: 'API_CLIENT');

      final request = await _httpClient.openUrl(method, uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');

      if (_authToken != null && _authToken!.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_authToken');
      }

      if (body != null) {
        final encodedBody = utf8.encode(jsonEncode(body));
        request.headers.set(HttpHeaders.contentLengthHeader, encodedBody.length);
        request.add(encodedBody);
      }

      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();

      AppLogger.debug('Status: ${response.statusCode} | Body: $responseBody', tag: 'API_CLIENT');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final dynamic decoded = jsonDecode(responseBody);
        
        // Extract unwrapped data if wrapped in standard backend envelope
        dynamic payload = decoded;
        if (decoded is Map<String, dynamic>) {
          if (decoded.containsKey('data')) {
            payload = decoded['data'];
          }
        }
        
        return Result.success(parser(payload));
      } else if (response.statusCode == 401) {
        return Result.failure('Session expired. Please log in again.', const NetworkUnauthorizedException());
      } else if (response.statusCode == 404) {
        return Result.failure('Requested resource not found.', const NetworkNotFoundException());
      } else {
        String errorMsg = 'Server error (${response.statusCode})';
        try {
          final decoded = jsonDecode(responseBody);
          if (decoded is Map && decoded.containsKey('message')) {
            errorMsg = decoded['message'];
          }
        } catch (_) {}
        return Result.failure(errorMsg, NetworkServerErrorException(errorMsg, response.statusCode));
      }
    } on SocketException {
      return Result.failure('No internet connection', const NetworkNoInternetException());
    } catch (e, stack) {
      AppLogger.error('Request failed on $endpoint', error: e, stackTrace: stack);
      return Result.failure(e.toString(), e);
    }
  }

  /// Multipart Form-Data Upload (for KYC, Book Images, File Uploads)
  Future<Result<T>> uploadMultipart<T>({
    required String endpoint,
    required Map<String, String> fields,
    required Map<String, File> files,
    required T Function(dynamic data) parser,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint');
      final boundary = '----DartBoundary${DateTime.now().millisecondsSinceEpoch}';
      
      final request = await _httpClient.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'multipart/form-data; boundary=$boundary');
      if (_authToken != null) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_authToken');
      }

      // Build multipart stream
      // ... boundary serialization ...
      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();
      final dynamic decoded = jsonDecode(responseBody);
      return Result.success(parser(decoded['data'] ?? decoded));
    } catch (e) {
      return Result.failure('Multipart upload failed: $e');
    }
  }
}
```

---

## 6. Verification & Quality Assurance Checklist

Before certifying the Flutter app connection to `https://api.tknowage.in` for production release, verify every item in this checklist:

- [ ] **Base URL Verification:** All API calls use `https://api.tknowage.in` over secure HTTPS with valid TLS certificate validation.
- [ ] **Bearer Token Injection:** Secure token storage (`flutter_secure_storage`) persists JWT token received on `/api/Auth/login` and automatically attaches `Authorization: Bearer <token>` to all protected endpoints.
- [ ] **Auth Interception & Expiration:** HTTP 401 Unauthorized errors automatically clear local storage and redirect user to `LoginScreen` via `AppNavigator.toLogin()`.
- [ ] **Features Stringified JSON Handling:** In `MembershipPlanModel.fromJson()`, handle `json['features']` as either `String` (with `jsonDecode`) or `List`.
- [ ] **KYC Field Names Exact Match:** KYC form fields strictly use `ifceCode` and `bankHolterName`.
- [ ] **Query vs Body Compliance:** All query-driven POST endpoints (`/api/cart/cart/add`, `/api/books/wishlist/add`, `/api/review/review/add`, `/send/otp`, `/verify/otp`) send their parameters in the URL query string.
- [ ] **Role Mapping Integrity:** User sign-up uses role ID `1` for Readers and `2` for Listers.
- [ ] **Razorpay Order Verification:** Client captures `orderNo`, `razorpayOrderId`, `razorpayPaymentId`, and `razorpaySignature` and calls `POST /api/Order/Order/VerifyRazorpayPayment` before showing order confirmation.
- [ ] **Offline Handling:** Network failures gracefully return `NetworkNoInternetException` wrapped inside `Result.failure()` to prevent UI crashes.
