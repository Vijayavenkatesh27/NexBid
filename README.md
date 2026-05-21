# NexBid

NexBid is a SwiftUI marketplace prototype built for the **Zeerostock Mobile App Development Assignment**. The app demonstrates role-based authentication, basic ecommerce functionality, supplier product uploads, auction bidding, and minimal admin controls in one clean iOS prototype.

The assignment does not require a production-ready app, so this project focuses on practical execution, readable architecture, clean UI, and complete feature flow.

## Assignment Objective

The app combines:

- Basic ecommerce marketplace functionality
- Auction and bidding functionality
- Supplier product uploads
- Role-based authentication
- Minimal admin controls

The design takes inspiration from marketplace platforms such as Amazon, Flipkart, Meesho, and eBay while keeping the UI simple and assignment-friendly.

## Tech Stack

- SwiftUI
- MVVM architecture
- Firebase Authentication
- Firebase Firestore for role/profile lookup
- Swift Package Manager for Firebase dependencies
- Local in-app demo state for products, auctions, orders, and admin review flows

## Architecture

The app follows an MVVM-style structure with separated models, services, view models, and views.

```text
NexBid/
  Models/
    AppUser.swift
    MarketplaceModels.swift
    SupplierModels.swift
    AdminModels.swift

  ViewModels/
    AuthViewModel.swift
    UserMarketplaceViewModel.swift
    SupplierViewModel.swift
    AdminViewModel.swift

  Services/
    AuthService.swift

  Views/
    Root/
      ContentView.swift

    Auth/
      LoginView.swift
      SignupView.swift

    Components/
      AuthControls.swift

    User/
      UserHomeView.swift
      UserDashboardView.swift
      ProductListView.swift
      ProductDetailView.swift
      CartView.swift
      CheckoutView.swift
      OrdersView.swift
      AuctionListView.swift
      AuctionDetailView.swift
      UserProfileView.swift

    Supplier/
      SupplierDashboardView.swift
      SupplierProductsView.swift
      SupplierAuctionsView.swift
      SupplierOrdersView.swift

    Admin/
      AdminPanelView.swift
      AdminUsersView.swift
      AdminMarketplaceView.swift
      AdminOrdersReportsView.swift

  Assets.xcassets/
  GoogleService-Info.plist
  NexBidApp.swift
```

## Authentication

Authentication is implemented using Firebase Authentication.

Supported roles:

- `user`
- `supplier`
- `admin`

Signup supports only:

- User
- Supplier

Admin signup is intentionally disabled. Admin accounts are expected to be created manually in Firebase Authentication and assigned the `admin` role in Firestore.

### Firestore User Document

Each authenticated user should have a Firestore document:

```text
collection: users
document id: Firebase Auth uid

fields:
  email: string
  role: user | supplier | admin
```

Example:

```json
{
  "email": "admin@nexbid.com",
  "role": "admin"
}
```

The app also includes a fallback for `admin@nexbid.com` if Firebase Auth succeeds but Firestore is temporarily unavailable.

## Role-Based Navigation

After login, the app reads the user role and routes automatically:

```text
user     -> UserHomeView
supplier -> SupplierDashboardView
admin    -> AdminPanelView
```

## User Features

The user role includes a buyer marketplace flow.

Implemented:

- User login/signup
- Product browsing
- Product detail page
- Real remote product images
- Add to cart
- Cart quantity update
- Checkout screen
- Delivery address form
- Payment method selection
- Cash on Delivery support
- Place order
- My Orders page
- Order details
- Delivery tracking style UI
- Auction listing
- Auction detail
- Current highest bid display
- Bid validation
- Place bid
- Live countdown timer
- Profile screen
- Privacy and Help sections

## Supplier Features

The supplier role includes product and auction management.

Implemented:

- Supplier login/signup
- Supplier dashboard
- Product count
- Active products
- Pending orders
- Revenue summary
- Add product
- Product image preview
- Product title
- Product description
- Product price
- Product stock
- Product image URL
- Product status
- Product list
- Mark product out of stock
- Delete product
- Create auction
- Auction image preview
- Starting bid
- Bid increment
- Auction duration
- Live auction timer
- Auction detail
- Bid history
- Close auction
- Orders received
- Update order status
- Supplier profile
- Privacy and Help sections

Important product flow:

```text
Supplier adds product
-> Product status becomes Pending review
-> Admin approves/rejects listing
-> Approved products become visible to users
```

## Admin Features

The admin role provides marketplace control and review tools.

Implemented:

- Admin login
- Admin dashboard
- View users
- Block/unblock user demo status
- View supplier accounts
- Approve/suspend supplier demo status
- View product listings
- Approve product listings
- Reject product listings
- Remove product listings
- View auctions
- View current highest bids
- View bid history
- Close auctions
- View orders
- Update delivery status
- Revenue analytics
- Reports screen
- Admin profile/logout through reports tab

Assignment admin requirements covered:

- View users: Yes
- View product listings: Yes
- Approve/reject listings: Yes
- Multi-role admin handling: Yes

## Auction Flow

The auction module includes:

- Auction listings
- Auction detail screen
- Current highest bid
- Minimum bid validation
- Bid success/error message
- Countdown timer
- Supplier-created auctions
- Admin auction monitoring
- Bid history display

Current behavior:

- Bids update immediately in local app state.
- Mock/live local updates are acceptable for the assignment.
- For production, auctions should be saved in Firestore with real-time listeners.

## Product Approval Flow

Product listing approval is implemented for admin review:

```text
1. Supplier adds a product.
2. Product becomes Pending review.
3. Admin opens Marketplace/Product Review.
4. Admin can Approve, Reject, or Remove Listing.
5. Approved product appears in user product list.
6. Rejected product does not appear in user marketplace.
```

## UI/UX

The app includes:

- Proper role-based navigation flow
- Clean SwiftUI screens
- Responsive layouts using `ScrollView`, `VStack`, `LazyVGrid`, and flexible frames
- Shared NexBid theme
- Dark navy and orange marketplace styling
- Professional login/signup screens
- Role-specific dashboards
- Profile screens with Privacy and Help sections
- Basic loading and error handling

## Error Handling

Implemented:

- Login/signup validation
- Password length validation
- Invalid email messaging
- Firebase Auth error mapping
- Firestore unavailable messaging
- Signup/login loading indicators
- Launch session restore loading screen
- Form validation for checkout, products, and auctions

## State Management

The app uses `ObservableObject` view models:

- `AuthViewModel`
- `UserMarketplaceViewModel`
- `SupplierViewModel`
- `AdminViewModel`

For assignment/demo purposes, marketplace data is stored in shared in-app state. This allows user, supplier, and admin flows to interact in the same app session.

## Firebase Setup

1. Create a Firebase project.
2. Add an iOS app with the same Bundle Identifier used in Xcode.
3. Download `GoogleService-Info.plist`.
4. Place the file inside the `NexBid/` folder.
5. Enable Email/Password authentication:

```text
Firebase Console -> Authentication -> Sign-in method -> Email/Password
```

6. Create Firestore database.
7. Add user role documents in:

```text
users/{uid}
```

Document fields:

```text
email: string
role: user | supplier | admin
```

## Demo Accounts

Create demo accounts in Firebase Authentication and add matching Firestore documents.

Example:

```text
User:
email: user@nexbid.com
role: user

Supplier:
email: supplier@nexbid.com
role: supplier

Admin:
email: admin@nexbid.com
role: admin
```

Password can be any valid Firebase password configured during account creation.

## How to Run

1. Open the project in Xcode:

```text
NexBid.xcodeproj
```

2. Select an iOS Simulator.
3. Make sure `GoogleService-Info.plist` exists inside the `NexBid/` app folder.
4. Run the `NexBid` scheme.

## Build Verification

The project was verified with:

```bash
xcodebuild -project NexBid.xcodeproj -scheme NexBid -destination 'generic/platform=iOS Simulator' -quiet build
```

## Current Limitations

This is a prototype, not a production app.

Current limitations:

- Products, auctions, orders, reports, and admin actions use local demo/shared app state.
- Product images use remote image URLs instead of actual image upload storage.
- Bid updates are local to the app session.
- Block/unblock and supplier approval are demo statuses only.
- Orders created by users are not fully persisted to Firestore.
- No real payment gateway is integrated.

These choices are intentional because the assignment allows Firebase, mock APIs, or local prototype flows.

## Production Improvements

Recommended future improvements:

- Store products in Firestore.
- Store auctions and bids in Firestore.
- Use Firestore snapshot listeners for real-time bidding.
- Store orders in Firestore and sync between user, supplier, and admin.
- Use Firebase Storage for product image uploads.
- Enforce blocked user status during login.
- Add server-side validation for bids and auction closing.
- Add real payment gateway integration.
- Add push notifications.

## Assignment Coverage

Authentication:

- User login/signup: Covered
- Supplier login/signup: Covered
- Admin login: Covered
- Firebase Auth: Covered

Marketplace:

- Supplier add/upload products: Covered
- Product title: Covered
- Description: Covered
- Price: Covered
- Product image: Covered using image URL
- User browse products: Covered
- User product detail: Covered

Auction:

- Auction listings: Covered
- Current highest bid: Covered
- Place bid: Covered
- Countdown timer: Covered

Admin:

- View users: Covered
- View product listings: Covered
- Approve/reject listings: Covered
- Multi-role admin handling: Covered

UI/UX:

- Proper navigation flow: Covered
- Clean usable UI: Covered
- Responsive layouts: Covered
- Loading/error handling: Covered

Technical:

- Proper project structure: Covered
- Organized readable code: Covered
- API integration handling: Covered through Firebase Auth and Firestore role handling
- Basic state management: Covered with MVVM and ObservableObject

## Submission Notes

Recommended submission items:

- GitHub repository link
- Runnable Xcode project
- Short demo video or screen recording
- This README file

APK is not applicable because this implementation is an iOS SwiftUI project.
