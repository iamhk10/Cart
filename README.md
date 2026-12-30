# Cart

A Flutter shopping app (Android and iOS) with search, filters, wishlist, cart,
coupons, reward coins, multi-step checkout, Buy Now and order tracking.

It is a demo: the catalog, sellers, reviews, pincode rules and payments are
simulated on the device. No server, no real money.

## Run

```bash
flutter pub get
flutter run
```

Tests:

```bash
flutter test
```

## Project layout

| Folder | Contents |
| --- | --- |
| `lib/models` | Product, Variant, CartItem, Address, Order, Coupon, Review, UserProfile |
| `lib/data` | Catalog (24 products), categories, coupons, sample address |
| `lib/providers` | State (`ChangeNotifier`) with `shared_preferences` persistence |
| `lib/screens` | All screens |
| `lib/widgets` | Reusable UI |
| `lib/theme/app_theme.dart` | Colours, fonts, radii, button styles |
| `lib/utils` | Pricing, delivery rules, validators, formatting, storage |

## Make it yours

- **Look:** edit `lib/theme/app_theme.dart`.
- **Products:** edit `lib/data/catalog.dart`. Set `imageUrl` to show a photo;
  leave it empty for the icon placeholder.
- **Fees and offers:** `lib/utils/constants.dart` and `lib/data/coupons.dart`.

## Demo rules

| Rule | Value |
| --- | --- |
| Free Express delivery | ₹199 and above (else ₹29) |
| Free Standard delivery | ₹499 and above (else ₹49) |
| Platform fee | ₹5 |
| Coins | 100 welcome coins; earn 2% on delivery; redeem up to 10% of items |
| Coupons | `CART10`, `FIRST50`, `FREEBUY`, `SAVE200` |
| UPI offer | ₹25 off on ₹499 and above |
| Express pincodes | major cities, e.g. 110001, 400001, 560001, 800001 |
| Not serviceable | pincodes starting with 9 |

## Release signing

Release builds use your key when `android/key.properties` exists:

```properties
storeFile=/absolute/path/to/cart-release.jks
storePassword=...
keyAlias=cart
keyPassword=...
```

Without it the release APK is signed with the debug key, which is fine for
testing but not for stores. Never commit the key or this file.

On GitHub Actions, add these repository secrets instead
(Settings → Secrets and variables → Actions): `KEYSTORE_BASE64`,
`KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`. Then run the **Build**
workflow and download the APK/AAB from its artifacts.

## Store files

- [Privacy policy](PRIVACY.md)
- [Store listing text](STORE_LISTING.md)
- `store/` icon and feature graphic
