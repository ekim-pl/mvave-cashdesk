# Eksport i druk

Przed eksportem [wygeneruj obudowę](index.html) według wymiarów swoich urządzeń.

## Pobierz pliki

Rozwiń **Individual STL files and OpenSCAD source**, aby pobrać osiem plików STL do samodzielnego przygotowania w slicerze. Pobierz też skonfigurowany plik OpenSCAD, jeśli chcesz zachować edytowalny model.

Aby pobrać projekt 3MF z jednym obiektem na każdym stole:

1. Wybierz parę drukarka i slicer w polu **Printer and slicer** oraz materiał PLA lub PETG. Wybrany slicer i jego fabryczne profile muszą być dostępne na komputerze z generatorem. [Sprawdź obsługiwane zestawy i konfigurację](https://github.com/ekim-pl/mvave-cashdesk/blob/main/docs/pl/slicers.md).
2. Wybierz **Single color**, aby uzyskać jednolite części z pustym rowkiem na akcent, albo **Multicolor**, aby paski podstaw i akcenty ramek otrzymały osobne przypisania filamentu. W polu **Height shims** wybierz **TPU**, jeśli potrzebujesz elastycznych podkładek.
3. Wybierz **Download unsliced 3MF**, otwórz pobrany plik w wybranym slicerze i sprawdź wszystkie stoły przed pocięciem modelu na warstwy.

## Sprawdź obszar druku i podpory

- Dolna podstawa SMC‑PAD ma 248 mm szerokości, więc na stole o nominalnej szerokości 250 mm zostają łącznie 2 mm zapasu.
- Dolna podstawa SMC‑Mixer ma 277 mm szerokości. Spośród dostępnych presetów mieści się na stole Snapmaker Artisan.
- Sprawdź obszar dostępny po uwzględnieniu wykluczonych krawędzi i brimu. Obejrzyj podpory pod przednimi wpustami na jaskółczy ogon oraz przy przepustach na kable. Na wydrukach sprawdź zatrzaski i dostęp wtyczek do gniazd.

[Instrukcja dopasowania i montażu](https://github.com/ekim-pl/mvave-cashdesk/blob/main/docs/pl/assembly.md) opisuje dobór wkładek i podkładek oraz zakładanie ramek.
