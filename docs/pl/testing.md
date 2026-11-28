# Testowanie generatora

[English](../en/testing.md)

Uruchom szybki zestaw z katalogu repozytorium przy użyciu Pythona 3.9 lub nowszego:

```sh
python3 -m unittest discover -s tests -v
```

Testy uruchamiają serwer z tymczasowego katalogu roboczego, sprawdzają stronę główną, licencję i ilustracje oraz testują walidację i symulowane awarie przez interfejs lokalny. W tym trybie testy rzeczywistych narzędzi są pomijane.

## Test z OpenSCAD i slicerem

Uruchom podstawowy test eksportu w obrazie Dockera:

```sh
docker compose run --build --rm --no-deps \
  -v "$PWD/tests:/app/tests:ro" -v "$PWD/build:/app/build" \
  -e CASHDESK_REAL_TESTS=smoke generator \
  xvfb-run -a python3 -m unittest discover -s tests -v
```

Użytkownik w kontenerze musi mieć prawo zapisu do zamontowanego katalogu `build/`. Tryb `smoke` generuje projekt SMC‑PAD dla Generic Marlin w OrcaSlicer, sprawdza pobrany 3MF, po czym otwiera go ponownie i przygotowuje G-code dla stołu z zatrzaskami. Ustaw `CASHDESK_REAL_TESTS=full`, aby sprawdzić wszystkie siedem presetów i równoległy eksport STL. Jeśli masz pasujące narzędzia, fabryczne profile i działające środowisko graficzne, możesz też uruchomić na komputerze `CASHDESK_REAL_TESTS=full python3 -m unittest discover -s tests -v`.

## Pełna macierz eksportu

| ID presetu | Konfiguracja | Materiał główny | Podkładki | Kolory |
|---|---|---|---|---|
| `generic-orca` | PAD, otwarte ramki | PLA | Ten sam materiał | Jeden |
| `S1` | PAD, nakładki | PETG | TPU | Jeden |
| `S1-next` | PAD, otwarte ramki | PLA | TPU | Wiele |
| `U1-orca` | PAD, otwarte ramki | PETG | Ten sam materiał | Wiele |
| `U1` | PAD, nakładki | PLA | TPU | Wiele |
| `Artisan-orca` | Mixer, otwarte ramki | PETG | Ten sam materiał | Jeden |
| `Artisan` | Mixer, nakładki | PLA | TPU | Wiele |

Testy weryfikują pobrane archiwum ZIP, osiem stołów, położenie obiektów i ich siatki, zapisane ustawienia drukarki i procesu, przypisanie TPU oraz współdzielenie pozycji filamentu przez identyczne kolory. Dla każdego slicera otwierają przykładowy projekt 3MF i sprawdzają, czy slicer tworzy nowy G-code dla stołu 6. Test równoległy generuje oba warianty kontrolera jednocześnie i porównuje pobrane STL z siatkami zapisanymi w osobnych katalogach eksportu.

## Integracja ciągła

GitHub Actions uruchamia szybkie testy i tryb `smoke` po wypchnięciu zmian i przy pull requestach. Aby uruchomić pełny zestaw, wybierz **Actions → Generator tests → Run workflow**. Publikacja wydania również uruchamia pełny zestaw. Testy narzędzi zapisują pobrane projekty i logi pod `build/test-results/`. Po niepowodzeniu CI udostępnia zawartość tego katalogu, jeśli powstały pliki.
