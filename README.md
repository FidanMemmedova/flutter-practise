# shop_app

[DummyJSON](https://dummyjson.com/docs/products) API-dən məhsulları götürüb kartlarda göstərən Flutter tətbiqi.

- **Kartlar**: grid, basanda kiçilmə animasiyası, endirim nişanı
- **Pagination**: hər dəfə 20 məhsul, aşağı sürüşdürdükcə növbəti səhifə yüklənir (`skip` / `limit`)
- **Detail səhifəsi**: Hero animasiyası, şəkil qalereyası, sayılan qiymət, ulduzlar, stok göstəricisi
- Shimmer skeleton, pull-to-refresh, xəta ekranı və "yenidən cəhd et"

## Struktur

```
lib/
  main.dart
  models/product.dart            # Product + ProductPage
  services/api_service.dart      # HTTP sorğuları
  screens/products_screen.dart   # siyahı + pagination
  screens/product_detail_screen.dart
  widgets/                        # kart, şəkil, shimmer, fade animasiyası
```

## İşə salmaq

Flutter SDK lazımdır (macOS-da: `brew install --cask flutter`).

```bash
cd shop_app
flutter create . --project-name shop_app   # android/ios/web qovluqlarını yaradır, lib/-ə toxunmur
flutter pub get
flutter run
```

Testlər: `flutter test`
