Civilization VI in Dutch - @VERSION@
Not yet tested in the game.

INSTALL (Windows, Steam)
1. Close the game. It must have been started at least once before.
2. Right-click the zip, choose "Extract All", and open the new folder.
3. Double-click Install.bat. Windows may warn that the publisher is unknown,
   because the script is not signed.
4. Start the game, choose Nederlands as the display language in Options,
   quit completely, and start the game again.

UNDO
Set the game back to English, close it, and double-click Uninstall.bat.
Uninstall removes only the files that Install added.

WHAT TO TEST
1. Base game: menus, some turns, save, and load that save again.
2. Expansions: only 35 entries are in Dutch so far, as a test. Start a new
   game with the Gathering Storm rules and look for these:
   - Create Game, civilization list: Nederland (Rise and Fall),
     Zweden and Hongarije (Gathering Storm)
   - In the game: Gouverneurs and Tijdperkvoortgang (Rise and Fall),
     Wereldklimaat (Gathering Storm)
   Other expansion text is still English. That is expected.

PREFER TO DO IT BY HAND?
Copy the "Text" folder from this package into
Documents\My Games\Sid Meier's Civilization VI\
(with OneDrive this can be under OneDrive\Documents). To undo, set the game
back to English and delete that "Text" folder.

WHAT THE SCRIPT DOES
It copies the Dutch text files to the folder above and checks the copies. It
does not touch saves, mods or the game's own files, does not use the internet
and does not need administrator rights. It stops without changing anything if
the game is running or if the Text folder already has files from someone else.
You can read it in Notepad: tools\setup.ps1

CREDITS
Dutch translation by HendriXML, building on work by martinbc.
https://github.com/HendriXML/Civilization-6-Dutch-Translation
MIT License, see LICENSE.txt. Changes: see CHANGES.txt.
