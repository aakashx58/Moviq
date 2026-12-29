# PRD - Product Requirements Document

## Moviq

Everything moves with Moviq.

**Version:** 1.0  
**Status:** Draft  
**Last Updated:** December 2026

---

## 1. Overview

### 1.1 Product Vision

A clean, minimal, enterprise-grade Flutter logistics application that enables users to manage shipments, track deliveries in real-time, and maintain an organized dashboard of logistics operations.

### 1.2 Target Audience

- Small to medium logistics businesses
- Independent couriers and drivers
- Warehouse and inventory managers

### 1.3 Goals

- Provide a clean, intuitive interface for logistics management
- Enable real-time shipment tracking
- Support offline functionality for areas with poor connectivity
- Ensure data security and user privacy
- Maintain high performance (60fps, fast load times)

---

## 2. User Stories

### 2.1 Authentication

| ID | User Story | Priority |
|----|-----------|----------|
| AUTH-01 | As a user, I can log in with email and password so I can access my account | P0 |
| AUTH-02 | As a new user, I can register an account so I can start using the app | P0 |
| AUTH-03 | As a user, I can reset my password via email so I can recover access | P1 |
| AUTH-04 | As a user, I can stay logged in via token so I don't re-enter credentials | P1 |
| AUTH-05 | As a user, I can log out securely so my session ends | P0 |

### 2.2 Dashboard

| ID | User Story | Priority |
|----|-----------|----------|
| DSH-01 | As a user, I can view an overview of active shipments so I can monitor operations | P0 |
| DSH-02 | As a user, I can see key metrics (delivered, pending, in-transit) so I can assess performance | P0 |
| DSH-03 | As a user, I can see recent activity so I can stay updated | P1 |

### 2.3 Shipments

| ID | User Story | Priority |
|----|-----------|----------|
| SHP-01 | As a user, I can create a new shipment with details so I can schedule a delivery | P0 |
| SHP-02 | As a user, I can view a list of all shipments so I can manage them | P0 |
| SHP-03 | As a user, I can view shipment details so I can see full information | P0 |
| SHP-04 | As a user, I can update shipment status so I can reflect progress | P1 |
| SHP-05 | As a user, I can cancel a shipment so I can remove unnecessary deliveries | P1 |
| SHP-06 | As a user, I can search and filter shipments so I can find specific ones | P1 |

### 2.4 Tracking

| ID | User Story | Priority |
|----|-----------|----------|
| TRK-01 | As a user, I can track a shipment in real-time on a map so I can see its location | P0 |
| TRK-02 | As a user, I can view tracking history so I can see the shipment journey | P1 |
| TRK-03 | As a user, I can receive notifications on status changes so I am informed | P1 |

### 2.5 Profile

| ID | User Story | Priority |
|----|-----------|----------|
| PRF-01 | As a user, I can view and edit my profile information so I keep it current | P1 |
| PRF-02 | As a user, I can manage app settings so I can customize my experience | P2 |

---

## 3. Functional Requirements

### 3.1 Authentication

- Email/password login with validation
- Registration with email verification
- Secure token storage (encrypted local storage)
- Password reset flow
- Session persistence across app restarts

### 3.2 Dashboard

- Shipment count by status (pending, in-transit, delivered, cancelled)
- Recent shipments list (last 10)
- Quick action buttons (Create Shipment, View All)
- Pull-to-refresh support

### 3.3 Shipment Management

- Create shipment: sender, recipient, weight, dimensions, delivery date
- Shipment list with pagination
- Shipment detail view with all fields
- Status transitions: Pending → Picked Up → In Transit → Out for Delivery → Delivered
- Search by tracking number, recipient, or status
- Filter by status and date range

### 3.4 Tracking

- Interactive map view showing shipment location
- Real-time location updates (polling or WebSocket)
- Tracking history timeline
- Push notifications for status changes

### 3.5 Profile & Settings

- View/edit user profile (name, email, phone)
- Change password
- App theme (light/dark/system)
- Language selection
- Logout

---

## 4. Non-Functional Requirements

### 4.1 Performance

- App launch time < 2 seconds
- Screen transitions < 300ms
- List scrolling at 60fps
- Image loading with placeholder and cache

### 4.2 Reliability

- Offline mode: view cached data when offline
- Automatic retry for failed network requests
- Graceful error handling with user-friendly messages

### 4.3 Security

- All API communication over HTTPS
- Tokens stored in encrypted storage (flutter_secure_storage)
- Biometric authentication option (optional)
- No sensitive data in logs

### 4.4 Accessibility

- Screen reader support (TalkBack, VoiceOver)
- High contrast mode support
- Scalable fonts respecting system settings
- Minimum touch target 44x44 dp

### 4.5 Compatibility

- Android: API level 21+ (Android 5.0+)
- iOS: iOS 12+
- Flutter 3.0+
- Portrait and landscape orientations

---

## 5. Design Guidelines

### 5.1 Visual Design

- Clean minimal aesthetic
- Whitespace-focused layouts
- Limited color palette (primary, secondary, surface, background, error)
- Rounded corners (8px-12px radius)
- Subtle shadows and elevation
- Consistent typography scale

### 5.2 Interaction Design

- Smooth page transitions (fade/slide)
- Loading states for all async operations
- Empty states with clear messaging
- Success/error toasts
- Haptic feedback for key actions

### 5.3 Responsive Design

- Mobile-first approach
- Adaptive breakpoints (320px, 600px, 840px)
- Support for foldables and tablets (future)

---

## 6. Success Metrics

| Metric | Target |
|--------|--------|
| App crash rate | < 1% |
| Screen load time | < 2s |
| User retention (7-day) | > 60% |
| Shipment creation success rate | > 95% |
| Accessibility score | > 90% |

---

## 7. Out of Scope (v1.0)

- Driver mobile app (separate application)
- Web dashboard for admin
- Payment integration
- Multi-language support (beyond system locale)
- Barcode/QR scanning
- Route optimization algorithm

---

## 8. Future Considerations (v2.0+)

- Driver companion app
- Admin web dashboard
- Payment gateway integration
- Advanced analytics and reporting
- Route optimization
- Barcode scanning for package verification
- Multi-language support (i18n)
