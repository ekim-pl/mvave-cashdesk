# Pierwsza obudowa Cashdesk

[English](../en/quick-start.md)

Uruchom `docker compose up` w katalogu repozytorium albo [zainstaluj generator na komputerze](installation.md) i wykonaj `python3 src/generator.py`. Otwórz [http://localhost:8765](http://localhost:8765).

1. W polu **Lower controller** wybierz **SMC‑PAD** albo **SMC‑Mixer**. FM‑1 zawsze zajmuje tylną podstawę.
2. Wybierz otwarte ramki (**Flush open frames**) albo nakładki na panel (**Control overlays**). Oba warianty korzystają z tych samych podstaw. Jeśli później zmienisz wariant, wydrukuj pasujące ramki i załóż odpowiednie podkładki.
3. Wpisz szerokość i głębokość obudowy urządzenia. Wysokość zmierz od punktów podparcia do płaskiej powierzchni panelu, z pominięciem pokręteł i suwaków. W razie potrzeby zmień kąt, luz boczny i grubość podkładek. Ustawienia domyślne to 7° dla dolnego kontrolera, 15° dla FM‑1 i 0,8 mm luzu z każdej strony.
4. Wybierz **Generate case**. Przeciągnij model, aby go obrócić. Widok **Rear** pokazuje dostęp do gniazd, a **Exploded view** pozwala obejrzeć połączenie podstaw i zdejmowane części.
5. Rozwiń **Individual STL files and OpenSCAD source**, aby pobrać siatki części i edytowalny model. Aby pobrać projekt dopasowany do drukarki, wybierz drukarkę, slicer i materiały w sekcji **Export for printing**, a następnie **Download unsliced 3MF**.

Przy instalacji na komputerze każdy zakończony eksport OpenSCAD zapisuje siatki i skonfigurowany model w osobnym katalogu `build/export-*/`. W Dockerze katalog znajduje się [wewnątrz kontenera](docker.md#zachowanie-wygenerowanych-plików).

Przed drukiem sprawdź dostępny obszar stołu i rozmieszczenie podpór. Zobacz [konfigurację eksportu 3MF](slicers.md) oraz [instrukcję dopasowania i montażu](assembly.md).
