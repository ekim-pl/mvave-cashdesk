# Eksport STL i 3MF

[English](../en/slicers.md)

Pliki STL otworzysz w dowolnym slicerze obsługującym ten format. Aby przygotować projekt dopasowany do drukarki, z jednym obiektem na każdym stole, wybierz **Download unsliced 3MF**. Generator tworzy projekt za pomocą wybranego slicera na swoim komputerze. Otwórz pobrany plik w tym slicerze, przejrzyj stoły i przygotuj warstwy do druku.

## Obsługiwane presety drukarek

Wszystkie presety korzystają z dyszy 0,4 mm i fabrycznego procesu Standard 0.20 mm.

| Drukarka | Obsługiwane slicery | Nominalna szerokość stołu |
|---|---|---:|
| Generic Marlin (`MyMarlin`) | OrcaSlicer | 250 mm |
| Anycubic Kobra S1 | OrcaSlicer, Anycubic Slicer Next | 250 mm |
| Snapmaker U1 | OrcaSlicer, Snapmaker Orca | 270 mm |
| Snapmaker Artisan | OrcaSlicer, Snapmaker Orca | 400 mm |

SMC‑PAD wymaga 248 mm dostępnej szerokości. Na stole 250 mm sprawdź wykluczenia przy krawędziach. SMC‑Mixer wymaga 277 mm i mieści się w presecie Artisan. Sprawdź miejsce na brim i podpory. Eksporter włącza podpory, także te zaczynające się na modelu. Wyłącza brim, gdy łączny zapas miejsca jest mniejszy niż dwukrotność szerokości brimu z profilu.

## Materiały i kolory

1. Wybierz drukarkę i slicer oraz materiał główny PLA lub PETG.
2. Wybierz **Single color**, aby użyć jednej siatki na część i zostawić pusty rowek na akcent. Tryb **Multicolor** eksportuje paski podstaw i akcenty ramek jako osobne objętości w obrębie ich obiektów. Takie same kolory obudowy współdzielą pozycję filamentu.
3. W polu **Height shims** wybierz **Same material** lub **TPU**. TPU zostanie przypisany do wszystkich 16 okrągłych podkładek. Możesz także przygotować plik STL podkładek osobno z profilem TPU.
4. Pobierz 3MF i otwórz go w wybranym slicerze. Przypisz pozycje filamentu do załadowanych materiałów oraz sprawdź rozmieszczenie na stole i podpory. Obejrzyj warstwy przy przednich zaczepach na jaskółczy ogon i przy przepustach kabli.

## Konfiguracja slicera na komputerze

[Obraz Docker Cashdesk](docker.md) zawiera trzy obsługiwane slicery i ich fabryczne profile. Przy instalacji na komputerze zainstaluj wybrany slicer oraz jego fabryczne profile drukarki, procesu i filamentów, w tym TPU, jeśli go potrzebujesz.

| Klucz slicera | Domyślny plik wykonywalny | Domyślny katalog fabrycznych profili |
|---|---|---|
| `orca` | `OrcaSlicer` | `~/.config/OrcaSlicer/system` |
| `snapmaker` | `Snapmaker_Orca` | `~/.config/Snapmaker_Orca/system` |
| `anycubic` | `AnycubicSlicerNext` | `/usr/share/AnycubicSlicerNext/resources/profiles` |

Aby zmienić ścieżkę, przygotuj w katalogu repozytorium plik `.local-config.json` według [`config.example.json`](../../config.example.json). Pole `executable` wskazuje plik wykonywalny lub AppImage z prawem uruchomienia. Pole `config` zmienia katalog konfiguracji slicera, a `system_profiles` wskazuje bezpośrednio katalog z fabrycznymi profilami podzielonymi według producentów:

```json
{
  "backends": {
    "orca": {
      "executable": "/opt/OrcaSlicer/OrcaSlicer.AppImage",
      "system_profiles": "/opt/OrcaSlicer/resources/profiles"
    }
  }
}
```

Zmienna `MVAVE_CASHDESK_CONFIG` wskazuje inny plik konfiguracji projektu. Katalog profili musi zawierać pasujące fabryczne pliki JSON wraz z profilami nadrzędnymi, z których dziedziczą.

## Współdzielona konfiguracja slicerów

Ustaw `SLICER_BACKENDS_CONFIG` na ścieżkę do współdzielonego pliku JSON. Generator wczytuje kolejno wartości domyślne, ustawienia współdzielone i lokalne ustawienia projektu.

Jeśli Docker działa lokalnie na Linuksie, możesz uruchamiać slicer przez Compose. Skopiuj [`compose.slicers.example.yaml`](../../compose.slicers.example.yaml) do współdzielonej lokalizacji i podaj lokalne obrazy, których polecenie wejściowe uruchamia bezpośrednio CLI slicera. Pole `compose_file` wskazuje bezwzględną ścieżkę do pliku, a `compose_service` nazwę usługi. Przykład:

```json
{
  "backends": {
    "orca": {
      "compose_file": "/opt/slicers/compose.yaml",
      "compose_service": "orca",
      "system_profiles": "/opt/OrcaSlicer/resources/profiles"
    }
  }
}
```

Generator uruchamia jednorazowy kontener jako bieżący użytkownik i montuje katalog roboczy eksportu pod tą samą ścieżką bezwzględną. Pasujące fabryczne profile muszą być dostępne na komputerze z generatorem. Ustaw `compose_service` na `null` w lokalnej konfiguracji projektu, aby wrócić do bezpośredniego uruchamiania pliku wykonywalnego.

## Problemy z eksportem

- **Brak pliku wykonywalnego.** Sprawdź polecenie lub usługę Compose i uprawnienia konta uruchamiającego generator.
- **Nie udało się wczytać profilu.** Odszukaj wskazany profil drukarki, procesu lub materiału oraz jego profile nadrzędne w katalogu fabrycznych profili.
- **Część nie mieści się na stole.** Sprawdź podane wymiary i faktyczny obszar druku. Dla standardowego SMC‑Mixer wybierz Artisan, jeśli korzystasz z dostępnych presetów.
- **Brakujący lub niekompletny plik 3MF.** Sprawdź log generatora i zgodność wersji slicera z plikami profili. Możesz pobrać pliki STL i samodzielnie zaimportować je do slicera.
