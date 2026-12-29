# Nederlandse vertaling voor Civilization

> Deze versie is nog niet in het spel getest. Zie [CHANGES.txt](CHANGES.txt) voor de wijzigingen.

Een project dat vertaalbestanden voor Civilization 6 bevat. 

## Installatiebestand maken

`python3 installer/build.py "test version 3" civ6-dutch.zip` maakt een zip met `Install.bat` en `Uninstall.bat` voor Windows (Steam). De uitleg voor spelers staat in [installer/README.txt](installer/README.txt).

`python3 -I installer/safety.py .` controleert of de tekstbestanden geldig zijn en alleen Nederlandse tekst toevoegen.

## Handmatig installeren

Om te beginnen maak hier een map "Text" aan: -> 
C:\Users\\{Jouw gebruikersnaam}\Documents\My Games\Sid Meier's Civilization VI\Text  

Plaats hierin `LocalizationDatabase_Data.sql` en de map `nl_NL`, zodat er een directory:
C:\Users\\{Jouw gebruikersnaam}\Documents\My Games\Sid Meier's Civilization VI\Text\nl_NL
ontstaat.

LocalizationDatabase_Data.sql staat dan in 
C:\Users\\{Jouw gebruikersnaam}\Documents\My Games\Sid Meier's Civilization VI\Text

De vertaling bouwt voort op het werk van martinbc https://forums.civfanatics.com/threads/dutch-translation-civ-vi.605101
Waarvoor dank!

Inmiddels heb ik ook met behulp van Google Translate alle tekst vertaald. Het is echter voor één persoon ondoenlijk de grote hoeveelheid tekst goed na te kijken. Mochten anderen zich hiervoor willen inzetten, dan kan dat natuurlijk!
