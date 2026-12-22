# Recepti i plan obroka (Tema 5)

Projekat iz predmeta **Mobilne aplikacije (Flutter)**.

**Tim:** Maja Vesović (1. član), Kristina Timić (2. član)

Aplikacija nudi katalog recepata sa pretragom, omiljene recepte koji rade bez mreže i nedeljni plan obroka. Iz plana se automatski pravi spisak za kupovinu u kome su isti sastojci spojeni.

---

## Šta aplikacija radi

| Zahtev iz teme | Gde je urađen |
|---|---|
| Pretraga po **nazivu**, **kategoriji** i **sastojku** | `features/recipes` – ekran *Recepti* (polje za pretragu, prekidač Naziv/Sastojak, čipovi kategorija) |
| Detalji recepta sa **slikom, sastojcima i koracima** | `RecipeDetailScreen` |
| **Favoriti dostupni bez mreže** | ceo recept se čuva u SQLite bazi (tabela `recipes`), a slike preko `cached_network_image` |
| **Nedeljni planer** (dan i obrok) | `features/meal_plan` – 7 dana × doručak/ručak/večera, izbor nedelje |
| **Automatski spisak za kupovinu sa spojenim istim sastojcima** | `IngredientAggregator` + `GenerateShoppingList` |
| **Čekiranje stavki i deljenje spiska** | ekran *Kupovina*, deljenje preko `share_plus` |
| Dodatno: **skaliranje broja porcija** | detalji recepta, plan (porcije po obroku) i spisak (količine se preračunavaju) |
| Dodatno: **filteri po ishrani** | čipovi *Vegetarijanska* / *Veganska* na pretrazi |

I još: „Predlog za danas“ (nasumičan recept), ručno dodavanje stavki na spisak, deljenje recepta, srpski prevod kategorija.

### Obavezni tehnički minimum

| Oblast | Rešenje |
|---|---|
| Flutter + Dart 3, null safety | `sdk: ^3.5.0` |
| Material 3, telefon i tablet, svetla i tamna tema | `AppTheme` (M3, `ColorScheme.fromSeed`), `NavigationBar` na telefonu / `NavigationRail` na tabletu, mreže recepata sa promenljivim brojem kolona, izbor teme u podešavanjima |
| Navigacija | `go_router` sa `StatefulShellRoute` (4 grane) + rute `/recipe/:id` i `/settings` |
| State management | **samo Riverpod** (`Provider`, `FutureProvider`, `Notifier`, `AsyncNotifier`) |
| Lokalno skladište | **sqflite** za relacione podatke, **shared_preferences** za podešavanja |
| Testovi | unit testovi osnovne logike u `test/` (+ dva mala widget testa) |

---

## Arhitektura

Feature-first, tri sloja po funkcionalnosti. Zavisnosti idu samo ka unutra: prezentacija → domen ← podaci.

```
lib/
  main.dart                      otvaranje baze i SharedPreferences, ProviderScope
  app.dart                       MaterialApp.router, teme
  core/
    constants.dart               URL API-ja, osnovni broj porcija (4)
    db/app_database.dart         SQLite šema (recipes, plan_entries, shopping_state, manual_items)
    di/core_providers.dart       Riverpod provider-i za bazu, prefs i Dio
    error/failures.dart          NetworkFailure, NotFoundFailure...
    network/dio_client.dart
    router/                      go_router konfiguracija i putanje
    theme/app_theme.dart
    utils/                       nedelje, srpska množina
    widgets/                     AppShell, slika recepta, stanja (učitavanje/greška/prazno)
  features/
    recipes/
      domain/                    Recipe, Ingredient, SearchQuery, RecipeRepository,
                                 MeasureParser, InstructionParser
      data/                      MealDto, Remote (TheMealDB/Dio), Local (sqflite), RecipeRepositoryImpl
      presentation/              Pretraga, Detalji, Favoriti, provider-i
    meal_plan/
      domain/                    PlanEntry, MealType, MealPlanRepository, AddRecipeToPlan
      data/                      MealPlanLocalDataSource, MealPlanRepositoryImpl
      presentation/              ekran plana, izbor nedelje, panel „Dodaj u plan“
    shopping_list/
      domain/                    ShoppingItem, IngredientAggregator, GenerateShoppingList,
                                 ShoppingListFormatter
      data/                      ShoppingLocalDataSource, ShoppingListRepositoryImpl
      presentation/              ekran spiska
    settings/                    tema i podrazumevan broj porcija (shared_preferences)
test/                            ista struktura kao lib/
```

* Ekrani do podataka dolaze **samo preko repozitorijuma** (apstraktne klase u `domain/`), a implementacije se ubrizgavaju Riverpod provider-ima. Zato testovi koriste lažne repozitorijume bez baze i mreže.
* Domen ne zna ni za Flutter ni za bazu (npr. `ThemePreference` umesto `ThemeMode`).

### Kako radi spisak za kupovinu
1. Za izabranu nedelju čitaju se obroci iz plana (`plan_entries`).
2. Za svaki obrok se uzima recept iz lokalnog keša. Pri dodavanju u plan recept se uvek sačuva, pa sve radi bez mreže.
3. Sastojci se skaliraju: `faktor = porcije u planu / 4`.
4. `MeasureParser` čita mere iz slobodnog teksta (`200g`, `1 1/2 cups`, `½ tsp`, `2-3 cloves`, `to taste`).
5. `IngredientAggregator` spaja iste sastojke („Eggs“ i „egg“ su isto), sabira količine po jedinici (kg → g, l → ml), a mere bez broja čuva kao napomenu.
6. Čekiranja se čuvaju po nedelji i ključu sastojka (`shopping_state`), pa ostaju i kada se spisak ponovo izračuna.

---

## Pokretanje i pravljenje APK-a

Potrebno: Flutter (aktuelna stabilna verzija), Android SDK (Android Studio).

```bash
cd recepti_plan

# 1) Generisanje Android/iOS platformskih fajlova (postojeći fajlovi se NE prepisuju,
#    pa ostaje naš AndroidManifest sa INTERNET dozvolom)
flutter create . --project-name recepti_plan --org rs.fink --platforms android

# 2) Paketi
flutter pub get

# 3) Testovi
flutter test

# 4) Pokretanje na emulatoru/telefonu
flutter run

# 5) APK za predaju
flutter build apk --release
# rezultat: build/app/outputs/flutter-apk/app-release.apk
```

> Release APK se bez dodatnog podešavanja potpisuje debug ključem. To je dovoljno za instalaciju i odbranu.

### Provera rada bez mreže (za odbranu)
1. Sa uključenim internetom dodajte 2–3 recepta u favorite i u plan.
2. Uključite **avionski režim**.
3. *Favoriti*: recepti i slike se prikazuju, detalji se otvaraju.
4. *Plan* i *Kupovina*: plan, spisak, čekiranje i deljenje rade.
5. *Recepti* (pretraga) prikazuje poruku da nema mreže i dugme „Otvori favorite“.

---

## Podela posla

| Maja Vesović | Kristina Timić |
|---|---|
| Postavka projekta, arhitektura, `core` (tema, rute, baza) | Nedeljni plan obroka (domen, podaci, ekran) |
| TheMealDB integracija (Dio, DTO, repozitorijum) | Generisanje spiska: `MeasureParser`, `IngredientAggregator`, skaliranje porcija |
| Pretraga (naziv, kategorija, sastojak), filteri ishrane | Ekran spiska: čekiranje, ručne stavke, deljenje |
| Detalji recepta, favoriti offline | Podešavanja (tema, porcije), prilagodljiv raspored |
| Testovi: parser mera, DTO, repozitorijum recepata | Testovi: agregator, generisanje spiska, pomoćne funkcije |

## Izvor podataka
[TheMealDB](https://www.themealdb.com/api.php): besplatan javni API. Test ključ `1` je namenjen razvoju i edukativnoj upotrebi. Za objavljivanje aplikacije u prodavnici potreban je plaćeni ključ. Recepti su na engleskom jeziku, a interfejs aplikacije je na srpskom.

---

## Web verzija (iPhone preko Safari-ja)

Isti kod radi i u pregledaču. Na webu SQLite radi preko WebAssembly-ja (`sqflite_common_ffi_web`), a podaci se čuvaju u pregledaču (IndexedDB).

**Lokalna proba (Chrome):**
```bash
flutter create . --platforms web
flutter pub get
dart run sqflite_common_ffi_web:setup
flutter run -d chrome
```

**Objavljivanje (GitHub Pages):** `.github/workflows/web.yml` pri svakom push-u na `main` pravi i objavljuje web verziju na `https://<korisnik>.github.io/<repozitorijum>/`. U repozitorijumu je potrebno uključiti *Settings → Pages → Source: GitHub Actions*.

**Na iPhone-u:** otvorite adresu u Safari-ju → *Share* → *Add to Home Screen*.
