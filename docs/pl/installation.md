# Instalacja generatora Cashdesk

[English](../en/installation.md)

[Docker](docker.md) uruchamia generator i wszystkie obsługiwane slicery w jednym kontenerze. Aby uruchomić generator bez Dockera:

1. Zainstaluj Python 3.9 lub nowszy i OpenSCAD 2021.01 lub nowszy. Sprawdź polecenia `python3 --version` i `openscad --version` z konta, na którym uruchomisz generator. Serwer korzysta z biblioteki standardowej Pythona.
2. Upewnij się, że to konto może zapisywać pliki w katalogu `build/` repozytorium. Eksport 3MF wymaga też miejsca w katalogu tymczasowym systemu.
3. W katalogu repozytorium uruchom `python3 src/generator.py` i otwórz [http://127.0.0.1:8765](http://127.0.0.1:8765) w przeglądarce z włączonym JavaScriptem. Aby zatrzymać serwer, naciśnij Ctrl+C w terminalu.

Jeśli OpenSCAD znajduje się poza PATH, podaj jego ścieżkę przy uruchamianiu serwera:

```sh
OPENSCAD="/sciezka/do/openscad" python3 src/generator.py
```

## Zmiana adresu i portu

Jeśli port jest zajęty, uruchom `python3 src/generator.py --port 8766` i użyj portu 8766 w przeglądarce. Aby korzystać z generatora na innym urządzeniu w tej samej sieci lokalnej, podaj adres LAN komputera z generatorem. Przykład:

```sh
python3 src/generator.py --host 192.168.1.20
```

Dla tego przykładowego adresu otwórz `http://192.168.1.20:8765` na drugim urządzeniu.

Przejdź do [pierwszych kroków](quick-start.md). Jeśli potrzebujesz eksportu 3MF, [skonfiguruj slicer](slicers.md).
