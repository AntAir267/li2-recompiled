# LEGO Island 2 Recompiled 0.1.1-alpha

An unofficial native Linux version of LEGO Island 2: The Brickster's Revenge (2001, PC). It contains
nothing of the game: setup reads your own copy, translates the game's program into C on your computer
and builds it there.

**This is an early alpha. Nobody has played it from start to finish.** The town is the part that has
been played and checked. Please report what breaks.

## New in 0.1.1-alpha
- The skate park no longer crashes the game when you enter it, from the town or from the computer in
  Pepper's house.
- The menu at the end of a minigame (continue, restart, abort) takes the controller's A button.

## What you need
- Your own copy of the PC game, **English Version 2**: the CD, an image of it (.iso), or the installed
  game's folder. Setup checks the files and says so if it is another version, or if the game's program
  was changed by a patch; other languages and versions don't work yet.
- A 64-bit Linux PC with a graphics card and driver that support Vulkan 1.3.
- About 2 GB of free space, and some patience: setup compiles the whole game once.

## What works
- The main menu, starting a new game, the town, its opening scene, walking, jumping and the skateboard.
- Music, sound, speech and the movies.
- Any screen size in widescreen, full screen or in a window, at your screen's frame rate.
- A controller (Xbox layout), plugged in at any time, or the keyboard and mouse.
- Saving and loading in the town.

## What doesn't work, or not fully
- **Some music is silent** unless you add Windows' instrument file, which can't be included here: copy
  `C:\Windows\System32\drivers\gm.dls` from a Windows PC into `~/.local/share/li2-native`.
- The Native Renderer row in the display options is unfinished; leave it off.
- With VSync off, the frame limit's "on" doesn't limit the frame rate.

## What has hardly been tried
- Everything past the town. One player has got as far as the return from the desert, on a Steam Deck;
  otherwise the other islands and areas were only loaded in automatic test runs.
  Four of them (three island hubs and one more) crashed in those runs, which jumped straight in from an
  altered save; whether they work when reached by playing is not known.
- Most minigames, the ending and its movie. (The skate park was only run by an automatic test.)
- Alt+Enter on every desktop.

## Good to know
- The original asks for its CD while you play. This version doesn't need the disc after setup.
- Saves and settings are in `~/.local/share/li2-native`; the settings file is `options.txt`.
- LEGO and LEGO Island are trademarks of the LEGO Group. This project is not made, endorsed or supported
  by the LEGO Group or Silicon Dreams.
