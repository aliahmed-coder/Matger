# Matger 🛒

Matger is a modern, cross-platform e-commerce mobile application built using **Flutter** and engineered with strict clean code separation patterns. The codebase leverages state-of-the-art Flutter abstractions including **Riverpod** for robust state synchronization, **GoRouter** for advanced declarative page layouts, and full multi-language capabilities.

---

## ✨ Features

- 👤 **Secure Authentication Flow**: Token-based client onboarding pipelines matching standard login workflows.
- 📦 **Dynamic Product Browsing**: Seamless server interaction mapping extensive product variants, dynamic image carousels, pricing logic, and average user review scores.
- 🛍️ **Synchronized Cart Engine**: Local and server-synchronized cart modifiers allowing structural sizing, item counts, and real-time calculation overlays.
- ❤️ **Wishlist / Favorites Hub**: High-speed toggle management saving personalized product streams.
- 🗺️ **Comprehensive Address & Checkout Workflows**: Custom selectors tracking explicit shipment paths, promotional checkout coupons, and multiple billing gateways.
- 🎨 **Adaptive Theme Controller**: Full implementation of dark and light material mode palettes.
- 🌐 **Full Internationalization (i18n)**: Out-of-the-box support for **English** and **Arabic (العربية)** right out of native locales.

---

## 🛠️ Architecture & Tech Stack

This repository relies strictly on feature-driven module separations combined with core abstraction providers:

* **State Management**: `Flutter_Riverpod` for high-performance reactive UI binding.
* **Navigation routing**: `GoRouter` using stateful bottom-navigation navigation shells.
* **Networking Client**: `Dio` configured through a standardized HTTP `ApiClient` wrapper interfacing backend environments.
* **Image Delivery**: `CachedNetworkImage` safeguarding main-thread thread efficiency via optimized asset caching layers.

### 📁 Directory Structure Breakdown

```text
lib/
├── l10n/                               # Localization definitions (ARB sheets)
└── resources/
    ├── core/                           # System wide core implementations
    │   ├── api/                        # Strongly-typed models & backend schemas
    │   ├── network/                    # Dio Client API wrapper configurations
    │   ├── providers/                  # Central Riverpod business logic managers
    │   ├── theme/                      # Core styling sheets & adaptive dark palettes
    │   └── widgets/                    # Reusable modular visual block controls
    └── features/                       # Pure UI Screen Layers split by context
        ├── auth/                       # User login dashboards
        ├── home/                       # Core storefront view feed grids
        ├── product_details/            # Specifications, variations, & user reviews
        ├── cart/                       # Order item calculation arrays
        ├── checkout/                   # Shipping selection and final billing gates
        ├── order_history/              # Historic receipt timelines
        └── profile/                    # Preferences, addresses, and local settings
