# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- **Icon and Title by Window State:** Task Styling › Main can dim the icon of an inactive or minimized task (in both modes) and, on a classic panel, make the active title bold and a minimized one dimmed.
- **Letter Jump:** A shortcut of your choice shows a letter on every task button, by its place: the home row first (A, S, D, F…), so a pinned app keeps its letter; pressing that key switches to the task. A group's letter (when a group is combined into one button) shows its windows, each with a letter of its own, in the group's tooltip as hovering over it shows it, with the note and its countdown moved over it. A small note by the panel shows while the letters are on. Esc, the shortcut again, a click elsewhere or the timeout (5 seconds by default; set or turned off next to the option) cancels it, and the keyboard goes back to the window that had it. The keys go by their place on the keyboard, so the letters work in any layout. For the icons-only mode. Off by default; turned on under Task Actions › Keyboard. Its shortcut is Meta+J, changed in System Settings › Shortcuts with the others; if something else already has Meta+J, the settings page says what.
- **Extra Items with Shift:** Holding Shift while opening a task's menu, or a window's menu in its tooltip, adds:
  - "Force Quit", which kills the app's process (every window's process for a group), for an app that no longer responds to Close. In the icons-only mode, its icon then goes away on the panel with an animation of your choice: "Burn", where it burns away from the panel edge on, or "Blaze", where cartoon flames engulf it and turn into puffs of smoke. The buttons next to it move in once the icon has mostly gone.
  - "Restart": closes the app and starts it again once it has quit.
  - "Copy": the PID, the app ID or the path of the app's .desktop file.
  - "Edit Application…", as in the app menu, for a pinned app that isn't running: opens it in the Menu Editor. Changes made there (name, icon, command) show on its button without pinning it again. Only with the Menu Editor installed.

  Each item, and the Force Quit animation, can be turned off under Context Menu.
- **Quick Setup:** A new first settings page with the most used options, laid out like System Settings' Quick Settings: the display mode and the window indicator style picked from small panels drawn with the widget's own task buttons (the indicator ones set a matching look, such as rounded dashes), icon size, the group overlay, app signals, Meta+1 to Meta+9 with a picture of the task numbers, grouping and tooltips. Buttons under each group open the section with the rest of its options.
- **Mouse Wheel Over Group Buttons:** The wheel over a group button, and off the buttons, has its own action, with and without Ctrl. Off the buttons: cycle through all tasks, adjust the active window's volume, or nothing; until it's changed, it follows the task buttons. Over a group button: cycle through the group's windows or through all tasks, adjust the group's volume, or nothing. The Shift option shows only while a list is set to adjust the volume: with Shift, the wheel adjusts the system volume instead. "Cycles through tasks of the current group" only ever worked over a group button and did nothing elsewhere; it's now the group action, and existing settings keep working as before.
- **Volume Controls in Tooltips Option:** The volume controls in tooltips have their own option, "Show volume controls", under the tooltips' media controls. They used to come and go with "Mark applications playing audio"; until the new option is changed, it follows that one as before.
- **Tooltip Thumbnail Height:** New "Thumbnail height" option under Task Tooltips, next to the thumbnail aspect ratio: window thumbnails can be made bigger (up to 300 %) for high-resolution screens, or smaller; the width follows the chosen aspect ratio. The window title and media controls follow the thumbnail width.
- **Badges as Dots:** New "Show badges as dots" option under Indicators: never, always, or only when the badges would be smaller than a set size (the default, 10 px). A dot grows into the full badge while its task is hovered.
- **No Tooltips for Pinned Apps That Aren't Running:** New option under Behavior, below "Show tooltips": keep tooltips for running apps but don't show them for pinned apps that aren't running, whose tooltip only repeats the app's name and description. Off by default.
- **Window Count on Group Buttons:** In the classic mode, a button that combines several windows shows their number in brackets at its right edge, after the app name, such as "Dolphin (4)". A title too long for the button is shortened before the number, never the number itself. "Show window count" under Task List › Grouping turns it off.
- **KWin and Fonts in the Diagnostic Report:** `make diag` also lists the enabled and disabled KWin effects, compositing and Xwayland scaling settings, whether tiling is on, the system fonts with their rendering settings and the animation speed: the values changed from the defaults.
- **Title Font:** New "Title font" option for the classic mode under Task Layout › Buttons: task titles can use any font, size and style instead of the system font. The active window's title stays bold. (#52)
- **Keyboard Tab Under Task Actions:** Meta+1 to Meta+9 can be turned off for a widget, so the shortcuts go to other Fancy Tasks NG widgets or nowhere. Holding the modifiers of these shortcuts (Meta by default) shows on the first nine task buttons the key that activates each of them; each shortcut counts on its own, so a task whose key was changed in System Settings shows its key while its own modifiers are held. Both are on by default, on the new Keyboard tab, with a button that opens the shortcuts in System Settings; clicks and the wheel are on the Mouse tab.
- **Choosing What a Task's Menu Shows:** Under Context Menu, each optional part of a task's menu can be turned off: the app's own actions, Places, recent files and folders, browsing history, media controls, Mute and Move to Desktop (with "Hide with only one virtual desktop" under it). The page has the menu without Shift and the menu with Shift side by side. All but the browsing history are on by default.
- **Progress Ring:** A new progress style under App Signals › Progress: a ring around the notification count that follows its shape, a circle or a pill for longer numbers. Without a count the ring is drawn alone where the count would be. While badges are shown as dots, the progress is a small pie in place of the dot instead.
- **Icon Replacements:** Any app on the panel can have an icon of your choice, kept in the widget's settings: the app's own .desktop file is left as it is, and the menus and the rest of the system keep the usual icon. A new Icon Replacements tab under Task Styling lists the pinned apps and the running ones side by side, and the other replaced apps below them; a click on "+" or on a replacement picks an icon from the icon theme or a file (a file is copied into the widget's data folder, so moving or deleting the original doesn't lose it), × removes it. "Add Replacement…" finds any installed app, "Remove All Replacements" asks first. The Shift menu of a task has "Change Icon…" and "Restore Icon" too. An app with no .desktop file (or a broken one) is recognised by its window class. Stylization applies over a replaced icon. The tab exports and imports the replacements alone, a .zip with their icons in it (an icon pack of your own). Exported settings are now such a .zip too, with everything in it; importing asks which sections to take, the icon replacements among them. An imported icon from the icon theme comes by its name where the same theme is in use and from the file in the archive elsewhere, or always by name, or always from the file; the replacements are added to the current ones or take their place. Settings exported before, as .json, can still be imported.
- **Icon Stylization:** A new Stylization tab under Task Styling has a "Style" that draws every task icon in one way, so the panel looks like one set without another icon theme. "Outline" draws a line wherever the icon's color changes sharply, with a "Sensitivity" for how many details get one; "Lines" turns each icon into a cleaner, thin line drawing, with a "Thickness". "Monochrome" keeps only the brightness, stretched over each icon's own range so pale icons don't fade, with a "Contrast". "Colorization" picks the color: the theme's text color, the accent, a custom color, or each icon's own dominant or average color; Monochrome then runs in shades of it. "Hover highlight" brings the icons near the cursor back to life: in their original colors (a monochrome icon in full color, a line drawing with lines in the icon's colors, the default), or in one of the same colors. "Active task in color" shows the active window's icon in color: as it is in Monochrome, as a drawing in the icon's average color in Outline and Lines. Rounded icons and their background are stylized too, so with a background every icon becomes the same tile. Off by default.
- **Click Feedback on Task Buttons:** A click on a task button shows, like a click on an ordinary button: in the icons-only mode the icon shrinks a little and comes back, on a classic panel the button darkens for a moment. A quick click shows it too, and so does activating a task with Meta+1 to Meta+9. Off by default; turned on under Task Actions › Mouse.
- **System Monitor in the Widget's Menu:** The widget's own menu, on a right-click off the task buttons, can have System Monitor, as Task Manager on Windows. Off by default; turned on under Context Menu → Widget Menu.
- **Audio Mark Appearance:** The audio mark has its own tab under App Signals: its size relative to the notification count, its color (the theme's, the accent or a custom one) and an optional round background like the count's.

### Changed
- **Closing and Unpinning Animations:** The animations for closing a task by middle-click and for unpinning an app by dragging it off the panel are picked instead of turned on with a checkbox: "Smoke", the animation from before, or "Shatter", where the icon breaks into pieces that fly off with a flash, sparks and a puff of smoke. Settings turned on before keep "Smoke". Each choice, the Force Quit ones too, is a button that shows a moment of its animation, and while it's pointed at, an icon going away with it (for unpinning, once dragged off), so they can be told apart before picking one. Like the animations themselves, they show in the icons-only mode only.
- **Settings Look:** Options sit on panels of a fixed width in the middle of the window, aligned to the left, with the preview above them as wide; Quick Setup has a panel for each group, with app signals, grouping and tooltips side by side.
- **Tooltip Transitions:** Moving the cursor from one task to another no longer makes the tooltip wobble. The tooltip glides to the new button and grows or shrinks around the middle of its side facing the panel; a group's thumbnails show in place right away while the tooltip widens over them.
- **Tooltip Distance:** Tooltips open close to the panel instead of well away from it. When hover zoom makes an icon stick out of the panel, the tooltip keeps the same small distance from the zoomed icon.
- **Badge Layout:** In icons-only mode the audio and notification badges are now sized and placed from the task button rather than from the icon, so changing the icon's size or offset no longer drags them along or leaves the button's corners empty. They sit in the button's corners away from the panel edge: audio on the left and the count on the right on horizontal panels, audio on top and the count below on vertical ones. On hover they grow with the icon in place, from their corner facing the button's center, without shaking as the zoom animates, and a longer count widens away from the icon. Pointing at a badge keeps its task hovered, so the audio badge can be clicked while the icon is zoomed.
- **Audio Badge Icon:** The speaker is now drawn as a vector shape instead of a font glyph, so it looks the same whatever fonts are installed and stays sharp at any size; muted, it's crossed by a red "no" sign. Digits in the notification count are centered by their actual shape, no longer sitting high.
- **Larger Window Image in Thumbnails:** The gaps around a window's image in tooltips with thumbnails are narrower, both inside the thumbnail and along the tooltip's edge, so the image is bigger in a tooltip of the same size; the hover highlight still shows as a thin frame around it. Text-only tooltips keep their spacing.
- **Tooltip Volume Controls:** The volume slider on window thumbnails and in tooltips without thumbnails is now the same thin one as everywhere else in tooltips, and the wheel over it in a tooltip without thumbnails changes the volume too.
- **Settings Preview:** The preview at the top of the settings pages is now drawn by the widget's own task buttons instead of an imitation of them, so it shows the settings being edited the way the panel will: every indicator option, icon size and clipping, button colors, badges and so on.
- **Task Layout Settings:** A new first settings section, Task Layout, gathers what was spread over Appearance, Behavior and Advanced, in two tabs: Buttons (display mode, button width, inner padding, spacing, icon size and its offset from the panel edge, and a new "Lines of title text" option) and Placement (where new tasks appear, filling the panel, buttons in several rows, the widget on the desktop). Options that don't apply in the current mode are greyed out instead of hidden.
- **Task Styling Settings:** Appearance is replaced by Task Styling: Main (the icon's shape and backing; on a classic panel, the title's font and number of lines, moved from Task Layout), Stylization, Icon Replacements, Background and Effects; the cursor glow moved there from Advanced. The two button background options are now one choice: on all buttons, only on the active and hovered ones, or none. A greyed-out option has an (i) next to it that says why, in place of the info boxes about options that only work on a panel or on the desktop.
- **Window Indicators Settings:** Indicators becomes Window Indicators, with three independent switches on top: Fancy Tasks NG's own indicators, Plasma borders (in Breeze, the stripe along the panel edge) and the group overlay from the Plasma theme ("Standard group overlay", moved here from Behavior). Below them, the indicator options are split into Look, Size and Color tabs; while the own indicators are off, the tabs are greyed out and say so. The indicator color is now one choice: Plasma accent, dominant icon color or a custom color. Badges, the audio mark and progress stay on a page of their own, App Signals, for now.
- **Short Names in the Settings Sidebar:** The settings sidebar is narrow, and long section names broke mid-word in some translations. Translations can now give the sidebar short names (Russian does); each page keeps its full name as its title.
- **App Signals Settings:** Badges, the audio badge and progress have their own section, App Signals. On top, a new "Show app signals" switch turns all three off on task buttons without losing their settings, followed by the audio badge option and "Show signal badges as dots". Below them are Counter, Progress and Attention request tabs; the attention options moved here from Advanced.
- **Task List and Task Actions Settings:** What was left of Behavior besides tooltips is split into Task List (Filters, Grouping and Sorting tabs) and Task Actions. The wheel options there are a small table, over a group button or elsewhere, with and without Ctrl, and the Shift option says what it does. Clicking the active window's button is now a choice between minimizing it and doing nothing.
- **Task Tooltips Settings:** The tooltip options, the last ones left in Behavior, have their own section, Task Tooltips, in three blocks: the tooltip, window thumbnails and media controls. Turning tooltips off greys out the rest instead of hiding it. Behavior is gone.
- **Context Menu Settings:** The context menu options moved from Advanced to their own section, Context Menu, and the browser history option is no longer marked experimental. Advanced keeps exporting and importing the settings.
- **Setting Limits:** The icon size can no longer be set to zero, which hid the icons: it starts at 10 % (8 px for a size in pixels). Indicator sizes have realistic limits instead of 999 px: thickness up to 32 px, length up to 500 px, offset from the panel edge up to 32 px. Values saved before are kept.
- **Default Apps on the Pinned Applications Page:** The default web browser, mail client, file manager and terminal (new) are at the top of "Add Application", under "Default Applications", in place of the "Add Special Launcher" button. Here and in the list of pinned apps they show the icon of the app set in System Settings › Default Applications and its name under theirs, such as "Now: Vivaldi"; both change as soon as another app is set there, like the pinned app on the panel.
- **App List on the Pinned Applications Page:** "Add Application" lists the installed apps sorted by name, all at once, instead of filling in over a few seconds with a guessed set of popular apps first.
- **One Background Helper:** The badge bridge and the context menu helper now run as one Python process, and it no longer needs dbus-python (python3-dbus); PyGObject is enough.
- **Task Order After a Plasma Restart:** The saved order of tasks is put back as soon as all of them are on the panel again, instead of a fixed 1.5 s after the start. If some never come back (apps not reopened after a login), it's put back for the rest after the same 1.5 s as before.
- **Active and Minimized Windows in the Classic Mode:** As on classic taskbars, the active window's title is bold, and a minimized window's title and icon are dimmed.
- **Dragging Files Into a Window From a Group's Tooltip:** A file dragged over a thumbnail in a group's tooltip highlights the thumbnail and its window. Moving the file off the thumbnail on any side but the panel's activates that window, so the file can be dropped into it. Before, holding the file over a thumbnail activated its window after a moment, and the thumbnail over the button, crossed on the way to the others, often got there first. Dropping the file on a thumbnail opens it in that window, as before.
- **Tooltip After a Click:** A click on a task button hides its tooltip, as before; it now comes back as soon as the cursor moves on over the button, instead of only after leaving the button and pointing at it again.

### Fixed
- **Default Mail Client Launcher:** A "Default Mail Client" pinned from the settings didn't find the mail client set in System Settings. Pin it again to fix one pinned before.
- **Tooltips of Pinned Apps:** The tooltip of a pinned app that isn't running has padding around its text again, and a description that wraps no longer leaves wide margins at its sides.
- **Pinned Apps on a Classic Panel:** The icon of a pinned app that isn't running sits in the middle of its button instead of leaving a wider gap on its right.
- **Smoke Animation Ending:** The smoke at the end of the closing animation no longer flashes back for a moment as it disappears.
- **Context Menu of Some Apps:** Apps whose launcher is in a subfolder of the applications folder (Wine, q4wine) got no actions or recent documents in their menu, and a copy of an app's launcher in your own applications folder was ignored in favour of the system one.
- **Relocated User Folders:** With `XDG_DATA_HOME`, `XDG_CONFIG_HOME` or `XDG_CACHE_HOME` set, the context menu finds the places, recent documents, browser history and the user's own apps in those folders instead of the default ones under the home folder.
- **Hover Highlight on a Classic Panel:** Turning off "Icon hover effects", an icons-only option hidden in the classic panel mode, also took away the highlight of the button under the cursor on a classic panel. A classic panel now ignores the option and always highlights the hovered button, as Plasma's own task manager does. The cursor glow, another hover effect, is now also icons-only.
- **Badge Count Rounding:** Shortened counts were rounded up, so 9 999 read "10k" and 1 960 read "2k"; they now round down ("9.9k", "1.9k").
- **Urgent Badge for Windows Demanding Attention:** The notification count was meant to turn urgent when its window demands attention, but checked a property that doesn't exist.
- **Doubled Volume Controls in Tooltips:** An app playing a single audio stream with no media player (Telegram, for one) got the stream listed under its volume slider as well, with a second mute button and a second slider. The list now shows up only when there's more than one stream, or audio playing while the app's player is paused, and its sliders are the same thin ones as the app's instead of the theme's oversized slider.
- **Count Badge Shown With Badges Turned Off:** With "Show badges" off, an app that played audio also showed its notification count.
- **Notification Badges for Apps Reporting Another Id:** Badge counts and progress are now matched to a task by the process that sends them, then by app id as before. An app that reports an id other than the one of the desktop file it was started from, such as Telegram forks like 64Gram after recent updates, gets its badge again.
- **Launch Feedback on Every Panel:** With a widget on each screen's panel set to show only that screen's tasks, launching a pinned app showed the launch feedback on every panel. It now shows only on the panel it was launched from; a panel that pins the same app keeps its pin, without the busy indicator. Launches from elsewhere (the app menu, KRunner) still show everywhere, since there's no telling which screen they're for.
- **Pinned Apps Losing Their Activities:** Reordering pinned apps on the Pinned Applications settings page made every pinned app that was limited to certain activities show up on all of them. Apps pinned to only some activities also weren't recognized as pinned there, so they could be pinned a second time.
- **Unpinning by Dragging Off the Panel:** Dragging a pinned app off the panel to unpin it often dropped a copy of its .desktop file wherever the cursor stopped (on the desktop, in a Dolphin window) and left it pinned, and dropping it back onto the panel could unpin it instead. A pinned app is now unpinned exactly when it's dropped anywhere outside the widget, and no longer carries a file to drop.
- **Running Apps Jumping to the Start When Pinning From Settings:** With manual sorting, pinning or unpinning an app on the Pinned Applications settings page moved every running pinned app to the start of the panel, away from its pin. Only the pin added or removed changes now, as when pinning from a task's context menu.
- **Clicking a Pinned App in Settings Moved It to the Top:** On the Pinned Applications settings page, a plain click on an app (without dragging) moved it to the top of the list.
- **Shadow of a Zoomed Icon:** An icon zoomed out past the panel was meant to cast a shadow over what is behind the panel, but the shadow only came on for an icon bigger than the panel to begin with, and was too faint to see. It now grows in as the zoomed icon reaches out past the panel, and is clearly visible over a light window; stylized icons have it too.
- **System Volume Wheel Changed the Wrong Output:** With the wheel set to adjust volume, Shift+wheel (system volume) changed the first audio output in the list instead of the default one, which differ when there are several outputs (speakers, headphones, HDMI). It now changes the default output, the one Plasma's volume applet shows.
- **Background Helper After a Plasma Restart:** A Fancy Tasks NG background process left over from before a Plasma restart or an update could keep running and answer only the Plasma it was started for. The Pinned Applications page then showed only the default apps, pinned apps showed their .desktop file names, and copies of the process piled up with every restart. A new one now takes over from the old one, which quits, and it quits by itself once its Plasma is gone.
- **Screen Reader Descriptions of Task Buttons:** The "N new messages" part was read out only while the button was hovered, and with hover tooltips off a group button set to show its tooltip on click was described as "Activate". The count now follows the badge, and a group button says what a click on it does: show the tooltip, show the windows side by side, or list the windows when the Window View effect isn't available.
- **Thumbnail Title and Close Button Off the Window Image:** With thumbnails in the screen's proportions, a window narrower or wider than the screen is shown with empty bands beside it, and the window title, close button and media controls sat on those bands, past the window image's edges. They're now placed on the window image itself.
- **Old Thumbnails in Tooltips:** A window's tooltip could show a thumbnail captured long ago while its live preview was loading; cached thumbnails older than two minutes are no longer shown.
- **"No Titlebar and Frame" Always Disabled:** The context menu item can be used again on windows that support it.
- **Volume Wheel Over a Pinned App:** With pinned apps kept separate from windows, Shift+wheel over a pinned app whose app is playing audio did nothing until its audio state changed.
- **Play/Pause in the Context Menu:** If playback started or stopped while the context menu was open, the item kept its old label and state, and clicking it did the opposite of what the player needed.
- **Mute From a Window Thumbnail Muted the Whole Group:** In a group's tooltip, Mute in a window thumbnail's context menu muted (and showed the state of) every window of the group. It now acts on that window's app process only, and the media controls in that menu show up only when the window's own process runs the player, as in its tooltip.
- **Context Menu Opening Before It Was Complete:** From the second time a task's context menu was opened (when its jump list was already cached), the menu opened before its media controls and mute item were added, so they could be missing or end up in the wrong place.
- **Thumbnail Menu Left Without Its Tooltip:** Moving the cursor from a window thumbnail into its context menu closed the tooltip and left the menu hanging. The tooltip now stays while the menu is open, and the menu closes when another task's tooltip takes over.
- **Mute Item Position in the Context Menu:** For a group, Mute sat at the top of the context menu, above the jump list; it's now below it, as for a single window.
- **Same Action on Wheel and Ctrl+Wheel:** Choosing the Ctrl+wheel action as the plain wheel action left both set to it, while the Ctrl box showed a different one. The two are now swapped.
- **Settings Undoing Changes Made From the Panel:** Pressing Apply in the widget settings put back the pinned apps and the "don't group" lists as they were when the settings page was opened, undoing apps pinned, unpinned or reordered on the panel in the meantime. Settings not changed on the page now keep their current values.
- **Helper Open to Any App (security):** The widget's background helper, which runs jump list actions, opens files and reads browser history for the context menu, answered every program on the session bus, so any app with bus access (Flatpak apps included) could make it run arbitrary commands, read or write files, or read the browsing history. It now only answers the Plasma shell that started it, and jump list actions are launched from the app's .desktop file instead of a command line passed to it.
- **Opening Recent Files and Places With Spaces:** Recent documents, folders and places whose path contains spaces (or a backslash) opened the wrong thing or nothing at all.
- **Forgetting Recent Documents:** Clearing an app's recent documents now goes through the activity manager instead of editing its database behind its back.
- **Browser History in the Context Menu:** Recent pages were often missing (visits the browser hadn't flushed to its database yet), the list could come up empty, and some apps whose names merely contain a browser's name (Hedgewars for Edge) got browser history lookups.
- **Badge Count Reset by Progress Updates:** An app reporting only its progress (or only its count) reset the other value, so a download in progress could clear the unread count.
- **Exporting and Importing Settings:** Failed for files whose path contains spaces or non-Latin characters.
- **Moving Tasks With Ctrl+Shift+Arrows:** With a filter that hides some tasks (only the current screen, only minimized windows and so on), the keyboard shortcut moved a different task than the focused one, or moved it to the wrong place.
- **Volume of New Audio Streams:** A new audio stream from an app got the volume it had last been set to in this session for that process id, overriding the volume the sound server restores for it, and could hand that volume to an unrelated app that later got the same process id.
- **Fill in Classic Mode:** "Fill free space on panel" was greyed out in the classic (icons + text) mode, yet always on there, so the widget took the whole panel with its buttons at one end. It can now be turned off in classic mode too, leaving the widget as wide as its buttons.
- **Rows With Narrow Classic Buttons:** In the classic mode with a small maximum button width, the widget kept a minimum width larger than a button and started a new row of tasks too late.
- **Preview Toggle Asking to Apply:** Showing or hiding the preview at the top of the settings pages, or changing its panel thickness, made the settings dialog ask to Apply. These are now remembered on their own.
- **Title Touching the Button Edge:** With the inner margins set to Small (Task Layout), a task's title in the classic mode ran up to the right edge of its button. It now keeps a small gap there.
- **Wheel Volume in Tooltips:** Scrolling over a tooltip's volume controls always changed the volume by 5%; it now uses the same step as the wheel over a task (the volume step set in the Audio Volume widget).
- **Media Controls Lingering in Tooltips:** After playback ended or its audio stream went away, a tooltip kept showing the media controls for up to two seconds. They now go away right away.
- **Stream List Flashing on Pause:** Pausing a player such as mpv or VLC from its tooltip briefly showed the list of audio streams.
- **No Audio Indicator on a Player's First Launch:** The first time a player such as mpv or VLC was started, its button showed no audio indicator and its tooltip no volume controls; starting it again worked.
- **Button Direction on the Desktop:** With the widget on the desktop and its button direction overridden, the button background, the side zoomed icons grow from, the volume overlay and the way into the tooltip still followed the widget's real placement instead of the chosen direction.
- **Meta+Number Shortcuts on Plasma 6.8:** Meta+1 to Meta+9 ("Activate Task Manager Entry 1–10") did nothing on Plasma 6.8 and later with only Fancy Tasks NG on the panels. They work again, keeping any keys changed in System Settings; with several Fancy Tasks NG widgets, a press goes to one of them, as with the stock task manager (#54).
- **Mouse Wheel Volume and Natural Scrolling:** The wheel over a task, its tooltip's speaker badge and its volume controls turned the volume down on wheel up when natural scrolling was on. Wheel up now always raises the volume and wheel down lowers it, consistent with stock Plasma Audio Volume applet; cycling through tasks still follows the natural scrolling setting.

## [2.3.0] - 2026-11-05

### Added
- **Cursor-Following Glow:** New option under Advanced → Effects: a soft glow on the panel underneath the task buttons that follows the cursor, tinted with the dominant color of the hovered app's icon and blending smoothly between apps. Off by default.
- **Fit Button Width to Title:** New option for the classic (icons + text) mode on horizontal panels: instead of every button being the maximum width, each button is as wide as its icon and title, kept between a configurable minimum and the existing maximum width. Titles longer than the maximum are still elided. Off by default (#52).
- **Tooltip Thumbnail Sizing:** Added a "Thumbnail aspect ratio" option under Behavior: screen-based sizing (the default) or sizing from window geometry. In window mode every thumbnail keeps the same height as in screen mode and is as wide as its window's shape makes it, so there are no empty bands at the sides and a small window's preview is never bigger than a maximized one's; it follows windows resized while the tooltip is open. Grouped previews are also constrained to the panel's screen (thanks @77x7, #49).
- **Shared Media Panel in Group Tooltips:** A browser plays every tab of every window from one process, with one media player, so there's no telling which of its windows in a group tooltip the audio comes from. Such an app now gets one panel with its media controls and volume below the window previews instead of controls on every window, or on the wrong one when the playing tab is in the background. Apps that run a process per window, like VLC or mpv, keep their controls on each window. The new "In group tooltips" option under the media controls settings can hide the panel.
- **Audio Streams in Tooltips:** When an app plays more than one audio stream, or plays audio its media player doesn't control (a browser's background tab, say), the tooltip lists the streams with a mute button, a volume slider and a level meter each, so the noisy tab can be found and silenced on its own. Clicking a stream's name brings up the window and, with Plasma Browser Integration, the browser tab it plays in. In a group tooltip, a window whose title matches a playing stream gets a speaker badge on its preview: click it to mute, scroll on it to change the volume.

### Changed
- **Task Sorting Settings:** "Do not sort" is gone from the Sort tasks list; it's now **Manually** with the new **Keep launchers separate** checkbox, as in Plasma's own Task Manager, and a hint under it explains what each choice does. With **Keep launchers separate** (the default) tasks can now be reordered too, as in Plasma's Icons-only Task Manager: pinned apps stay first and keep their slots when launched, and can be dragged among themselves, other tasks among themselves (#59). Without it any task can be dragged anywhere. Saved settings are unchanged.
- **Diagnostic Report:** Reworked `make diag` / `tools/diag.sh` to collect what's actually needed to diagnose a report: which installed copy plasmashell really loads (with its own version, install time and a content fingerprint) instead of the version of the source tree the script happened to be run from, whether plasmashell was restarted after the last install, whether every QML module the widget imports is present, whether the Python D-Bus bridges can run, the panel's settings next to the widget's, and only the log lines that concern Fancy Tasks NG instead of an unfiltered tail of the whole shell log. Detected problems are listed at the top of the report. The script no longer depends on the rest of the repository, so downloading just `tools/diag.sh` works as the bug report template says.
- **Task Order Storage:** Switched the saved task order from the deprecated `Qt.labs.settings` to `QtCore`'s `Settings`, silencing a deprecation warning plasmashell logged on every start. Both store into the same file, so the already-saved order is kept.

### Fixed
- **Meta+Number Shortcuts:** Restored `activateTaskAtIndex()`, the method plasmashell calls in response to Meta+Number shortcuts ‒ it was mistakenly removed as "dead code" in 2.1.0's refactor since it has no in-repo caller (it's invoked externally by plasmashell itself) (fixes #54).
- **Task Order Lost on Plasmashell Restart:** Already-running windows and manually-repositioned pinned buttons could land in the wrong spot after a `plasmashell --replace` restart, staying scrambled until fixed by hand. Fixed a real startup-ordering race in the task model configuration, and added a snapshot of the actual visible task order that's restored once the model settles after a restart, kept separately for each widget instance (fixes #53).
- **Tooltip Track Title Not Clickable:** Clicking the track/artist title in a tooltip's media controls (both the overlay-on-thumbnail and under-thumbnail styles) did nothing instead of activating the window, since the scrolling-text component silently absorbed the click (fixes #55).
- **Pinned App Jumping to the End After Closing:** With the default "Do not sort" mode, closing the last window of a pinned app put its launcher at the end of the pinned group instead of back in its own slot. Plasma's task model orders launchers in that mode by a row number that gets reshuffled when the launcher reappears; the mode now runs on the manual-sort model, which orders launchers by the pinned list itself. Manual reordering (drag-and-drop, Ctrl+Shift+arrows) stays limited to the "Manually" mode as before.
- **Tooltip Corners Poking Out of the Shadow:** The tooltip background's nearly square corners stuck out past its drop shadow, which a blurred shadow always draws fainter at the corners than along the edges - most visible on light themes. The tooltip now uses the theme's corner radius and a thin contrast outline, and a narrower shadow nudged slightly down and right that hugs the outline instead of thinning out at the corners (fixes #57).
- **Group Tooltip Media Controls Cut Off:** With media controls under the thumbnails, a group tooltip was sized to the thumbnails alone and cut the controls off (fixes #60).
- **Audio Indicator on the Wrong App:** With two separate installs of the same app running as separate tasks (e.g. two Firefox builds with different desktop files), the one that wasn't playing also showed the audio indicator, and muting it muted the other one. Audio streams now belong to the process that plays them: a stream whose process (or, for Chromium-family browsers that play audio from a helper process, its parent) owns a window is only ever shown on that window's task, even when the window is on another screen hidden by "show only tasks from the current screen". The app-name fallback is left for streams no window process owns, and notification sounds played by Plasma on an app's behalf no longer light up that app's audio indicator.
- **Tiny Window Previews on Ultrawide Monitors:** Tooltip thumbnails sized themselves from the physical monitor's aspect ratio, which on an extreme ultrawide screen squashed the preview into a sliver most windows rendered tiny inside of. Clamped to the range of ordinary desktop monitor shapes (4:3 through 21:9); normal screens are unaffected (fixes #55).
- **VLC Can't Be Resumed After Pausing:** After pausing VLC from a tooltip or the context menu, the Play button stayed disabled until plasmashell was restarted. VLC reports that it can't play while it starts up and never says when that changes, and Plasma keeps the stale value (its own Task Manager has the same problem). A paused player's Play button is now always enabled, and Play is sent to the player directly when Plasma would refuse it.

### Refactored
- **Media Attribution:** Replaced `AudioStreamManager` and the separate MPRIS model instances with a single `MediaRegistry` that decides which task an audio stream or media player belongs to, used by task buttons, tooltips and the context menu alike. Groundwork for the reworked group tooltip media controls.

## [2.2.0] - 2026-09-24

### Added
- **Attention Highlight:** Added a "Colorize the task button when a window wants attention" option with a custom color picker, using the same colorization effect as the existing button-color settings.
- **Configuration Export/Import:** Added "Export Configuration…"/"Import Configuration…" buttons on the Advanced page to back up and restore all settings as a JSON file.

### Fixed
- **Pinned Launchers Defaults:** "Reset to Defaults" for the Pinned Apps list now resets to the real default launcher set instead of an empty list.

### Refactored
- **Settings Pages:** Extracted the repeated Live Preview + scrollable form scaffold from the Appearance/Behavior/Indicators/Advanced pages into a shared component, and split the Pinned Apps page's per-item drag/reorder row into its own component. Removed dead defensive checks left over from earlier caching work. `cfg_*Default` values (used to silence KCM warnings) are now kept in sync with `main.xml` automatically on every build/install/test instead of by hand.

## [2.1.0] - 2026-09-21

### Added
- **Tooltip Media Bar:** Show an inline volume slider in the media bar when playback controls (e.g. play/pause/prev/next) are not present.
- **Task Filters:** Added an "Invert selected filters" option ‒ hides tasks matching the active filters (current screen, virtual desktop, or activity) instead of showing them, making it easy to set up a secondary taskbar for other screens/desktops (fixes #28).
- **Notification Badges:** Added a badge background color mode setting ‒ Adaptive (theme color, default), Fixed red (classic), System accent color, or Custom color with a picker (fixes #36).
- **Task Indicators:** Added a "Dim inactive indicators" option with a configurable opacity, decoupled from the active-highlight dimming logic, which is now restricted to grouped tasks to avoid unwanted dimming of single inactive window indicators (fixes #47).
- **Context Menu:** Added a per-activity pinning submenu for launchers, matching the stock Task Manager's behavior ‒ with a single activity, "Pin to Task Manager" behaves as before; with 2+ activities, it shows a submenu (On All Activities / On The Current Activity / one entry per activity) so a shortcut can be pinned to specific activities (fixes #50, thanks to @leferi99 for the port in PR #51).

### Refactored
- **Property Caching & Optimization:** Extensively cached configuration, global settings, and context properties across multiple QML components to resolve performance bottlenecks, reduce CPU load, and optimize binding evaluation. Affected components:
  - **Task & TaskList:** Added asynchronous loading for badge, media, expander, and volume controls to make task list generation smoother. Optimized badge loading on-demand based on unread counters and audio state, and simplified `minimumWidth` calculation when in `iconsOnly` mode.
  - **Task:** Cached parent and list configuration values.
  - **TaskIconBox:** Cached configuration settings and context properties.
  - **ToolTipDelegate:** Cached config properties to simplify delegate bindings.
  - **ToolTipInstance:** Cached delegate-specific properties and configurations.
  - **ToolTipMediaBar:** Cached media controller properties.
  - **Settings Pages & Live Preview:** Cached layout metrics, units, theme colors, and configuration properties. Resolved `qmllint` warnings regarding ID shadowing, unqualified property access, and legacy `PropertyChanges` syntax.
  - **Task Controls & Context Menus:** Cached properties in `ContextMenu`, `PlayerController`, and `MouseHandler`. Removed redundant audio stream manager volume initialization.
- **Dead Code Removal (~150 lines):** Cleaned up dead symbols across 8 files: removed unused aliases and functions in `main.qml` (`taskRepeater`, `needLayoutRefresh`, `hasLauncher`, `activateTaskAtIndex`), dead flags in `MouseHandler` (`isGroupDialog`, `handleWheelEvents`), unused row helpers in `Task` (`itemIndex`, `modelRow`), `iconSource` Kirigami icon layer and `isCrossed`/`highlightColor` in `Badge`, `showContextMenuWithAllPlaces` in `ContextMenu`. Removed 4 dead KConfig schema entries (`indicatorReverse`, `indicatorMinLimit`, `indicatorResizeLength`, `indicatorResizeThickness`) and 3 phantom `cfg_*` pairs with no schema backing. Simplified `Indicators.qml` position states by removing dead `indicatorReverse` branches (setting no longer existed in schema).
- **Bridge & JS Cleanup:** Removed 6 dead media bridge readonly properties and 2 forwarding methods from `ToolTipInstance` ‒ child loaders bind directly to `mediaController`. Removed per-badge-update `console.log` noise from `BadgeManager`. Removed 5 dead helpers from `layoutmetrics.js` (`rawLeft/Right/Top/BottomMargin`, `maximumContextMenuTextWidth`).
- **LivePreview Dependency Injection:** Promoted `cfg_page` from nullable `var` to `required property` in `LivePreview.qml`, removing 11 defensive null-guards ‒ all 4 instantiation sites always supply the value.
- **Python Bridge:** Replaced 2 `subprocess qdbus6` shell-outs in `desktop_actions.py` with native `dbus-python` calls (`get_current_activity`, `ResourcesScoring.EmitChanged`). Moved deferred `dbus`/`GLib` imports to the top of the module.
- **Indicators Position Logic:** Deduplicated the near-identical edge-matching condition repeated across the 4 position `State`s (bottom/left/right/top) into a single `edgeMatches()` function; this also surfaced and removed one branch that was already fully redundant with the others.
- **Context Menu & Desktop Actions Cache:** Unified cache-key construction between `query()`, `prefetch()`, and `_doQuery()` in `DesktopActionsManager` behind one shared helper, and deduplicated the "should show browser history" predicate that was independently repeated in `Task.qml` and `ContextMenu.qml`.
- **Tooltip Root Index:** Replaced an implicit `||`-fallback for the tooltip's model index with an explicit check, removing reliance on an unenforced assumption about `modelIndex()`'s return value.

### Fixed
- **Badge Icon Color:** Fixed `Kirigami.Icon` color binding in `Badge.qml` to respect custom badge background color modes (modes 1, 2, and 3) in addition to urgent state (fixes #36).
- **Wayland Startup & Fit Content Panel:** Fixed the panel becoming invisible after logging into a Wayland session in "Fit Content" mode by preventing the plasmoid from shrinking to zero width/height during the initial startup phase before the tasks model is populated (fixes #35).
- **Layout Direction:** Fixed the `reverseMode` setting getting stuck on "To the left" by adding the missing `onToggled` handler to the first RadioButton in the configuration UI (fixes #23).
- **Parabolic Zoom:** Fixed the parabolic zoom animation being inverted and broken when `reverseMode` is active (for both mirrored horizontal layouts and rotated vertical layouts).
- **Pinned Tasks:** Fixed pinned applications order not being respected and launched applications jumping to the end of the panel (fixes #24, #23).
- **Reordering:** Optimized drag-and-drop performance by reducing task switching delay and restoring smooth slide animations.
- **Tooltip Volume Control:** Resolved layout-managed anchors and parent/sibling anchors constraints warnings in `ToolTipMediaBar.qml` by wrapping the volume `RowLayout` in a parent `Item` container.
- **X11 Window Thumbnails (Plasma 6.7+):** Dynamically load X11 `WindowThumbnail` components only during active X11 sessions, preventing loading failures and warnings on Wayland under newer Plasma versions (fixes #25).
- **Icon Blur & Scale Origin:** Fixed icon scaling starting from the center instead of the panel edge. Resolved visual blurriness by utilizing a dynamic rendering size‒using native resolution when idle to maintain pixel-perfect sharpness, and switching to high-resolution texture on hover for smooth zooming (fixes #27).
- **Audio Controls & Context Menu:** Resolved context menu mute button toggle state inconsistencies and fixed potential audio control race conditions.
- **Plasmoid Sizing:** Fixed an issue where the plasmoid did not shrink to zero size when all visible tasks were filtered out (e.g., in "only minimized" or "only not minimized" modes), leaving an empty space on the panel (fixes #30).
- **Icon Sizing:** Fixed icons scaling up to giant sizes on right-click (context menu) when in classic mode or when hover zoom effects are disabled (fixes #29).
- **Tooltip Shrinkage:** Fixed an issue where the tooltip window would shrink to a small dot on show/hide and during transitions between task icons (fixes #32).
- **Indicator Dimming:** Fixed inactive-indicator dimming not applying to single (non-grouped) windows and decoupled the setting from `indicatorResize` (fixes #39).
- **Audio Mute Badge:** Fixed the mute badge remaining visible when "Indicate audio streams" is disabled (fixes #37).
- **File Descriptor Leak:** Fixed a crash caused by `plasmashell` running out of open files after extended use on Wayland, by guarding the PipeWire and X11 thumbnail loaders with the "Show thumbnails" setting so they stop grabbing frames when thumbnails are off (fixes #42).
- **Blank Tooltip Frame:** Fixed an empty tooltip frame appearing when "Show tooltips" is disabled (fixes #46).
- **Tooltip Fallback Icon:** Fixed the fallback app icon in tooltips briefly flashing before a live PipeWire preview loads, and fixed a bug where, once the fallback's fade-in animation had run, the icon's visibility could get permanently stuck regardless of the actual thumbnail state (thanks to @77x7 for the fix in PR #48).
- **Live Preview Thumbnail Cache:** Fixed a cached window preview sometimes failing to display or update in the tooltip fallback image, caused by a property reassignment that didn't propagate through the delegate chain.
- **Desktop Actions Cache Miss:** Fixed jump-list/recent-documents lookups missing their prefetched cache entry (and re-querying over D-Bus unnecessarily) for pinned, non-running applications, caused by inconsistent cache-key construction.
- **Desktop Actions Bridge Freeze:** Bounded the D-Bus call timeout when querying the current KDE Activity from the desktop-actions bridge, and reused a single D-Bus connection instead of opening a new one per call, preventing the bridge's single-threaded event loop from freezing indefinitely if the Activity Manager becomes unresponsive.

## [2.0.1] - 2026-06-08

### Fixed
- **Configuration UI:** Resolved an issue where the configuration dialog would fail to load (showing a `Unable to assign [undefined] to bool` error in plasmoidviewer) due to missing ID references in the `LivePreview` component on the Behavior, Indicators, and Advanced tabs.

## [2.0.0] - 2026-06-07

### Added
- **Task Alignment**: Added an option to align task icons to the center of the panel.
- **Live Preview**: Added a live preview component to the configuration window. You can now see changes applied in real time before saving them.
- **Icon Shape**: Added an option to visually round application icons. You can also enable a background behind the icons, the color of which automatically adapts to the icon itself or uses the system accent color (thanks to @Autumn1164 for the idea in issue #9).
- **Parabolic Zoom**: Added a new icon magnification effect on hover ‒ a smooth "wave" animation (thanks to @slynobody for the request in issue #12).
- **Progress Indicators**: You can now choose the visual style of download/copy progress indicators on icons (e.g., full background fill or a progress strip on any side).
- **Pinned Apps Improvements**: Completely redesigned the pinned applications management interface in the settings. Additionally, you can now optionally unpin an application by simply dragging its icon out of the panel.
- **Notification & Task Badges**: Messengers and email clients (Telegram, KMail, etc.) now display unread message counters. File managers and browsers (Dolphin, Firefox) display the number of active tasks (downloads, copying, etc.). For pinned applications, this works even if the program is running in the background with no open windows.
- **Volume Control via Mouse Wheel**: Added a new optional setting (thanks to @ZeusOfTheCrows for PR #18) to change the volume of a specific window by scrolling the mouse wheel over its icon. Holding the Shift key adjusts the global system volume.
- **Media Controllers**: Added an option to hide media controls in tooltips or display them *below* the window thumbnails so they don't overlap the preview image (thanks to @GLUBSCHI-GD for the implementation in PR #16).
- **Removal Effects**: Added an optional "explosion/smoke" visual effect. It triggers when closing a window (by middle-clicking the icon) or when unpinning an application.
- **System Integration**:
  - Added support for the "Recent Documents" list in the right-click context menu.
  - Added a fully functional "Places" submenu for the Dolphin file manager directly from the panel.
  - (Experimental) Added tab history reading for popular browsers (Firefox, Chromium).
- **Hide Minimized Windows**: Added an option to hide minimized windows from the panel (thanks to @sirherrbatka for the request in issue #6).

### Changed
- **Drag & Drop**: Reordering tasks with the mouse is now smoother and more predictable. A clear visual drop indicator has been added.
- **Tooltips**: Updated the appearance of tooltips. Old textual counters for grouped windows have been replaced with elegant graphical badges.
- **Task Indicators**: The indicator styles settings menu has been simplified. Added separate visual configurations for active windows and inactive hovered windows.
- **Settings Interface**: The configuration menu is now more user-friendly, with many new options and pleasant drop shadows when scrolling through lists.
- **Plasma 6 Optimization**: The internal architecture was completely rewritten to comply with modern KDE Plasma 6 standards, resulting in smoother animations and improved overall stability.

### Fixed
- **Multi-row Layout**: Fixed bugs with the positioning and size of icons when the panel consists of multiple rows or columns. Previously, icons could shrink incorrectly or overflow the boundaries.
- **Large Window Previews**: Fixed the "Show large window previews" setting (triggered when clicking on a grouped task) ‒ previously nothing happened when this was enabled (thanks to @Arclover524 for reporting in issue #17).
- **Audio Control**: Fully fixed unmuting via the task's speaker icon click and through the context menu. Also fixed a visual bug where the sound badge was hidden under the application icon (thanks to @kaos-55 for reporting in issue #4 and @ZeusOfTheCrows for the fix in PR #15).
- **Context Menu Buttons**: Resolved a bug with non-functional window control buttons (Close, Minimize, Maximize) (thanks to @Vistaus for reporting in issue #2), and fixed the "Move to Desktop" option (thanks to @bitran0 for reporting in issue #8).
- **Interface Glitches**: Fixed an issue where the context menu would close randomly or prematurely.
- **Classic Mode**: Fixed the alignment and scaling of elements in the mode where the icon is displayed alongside text (like in older Windows versions).

### Removed
- Removed broken or outdated indicator styles and animations, as well as legacy code that slowed down the panel and hindered compatibility with new KDE Plasma versions.
- Cleaned up old documentation files and unnecessary technical files.

...and more!

## [1.1.1] - 2026-03-11

### Fixed
- Fixed a backend layout issue that caused unnecessary and repetitive spam in the system journal.

## [1.1.0] - 2026-03-04

### Changed
- **Unified Tooltip Design**: Grouped tasks now use a consistent, modern tooltip interface regardless of whether window thumbnails are enabled or disabled. 

### Fixed
- Resolved erratic Drag-and-Drop behavior over grouped tasks when thumbnails were disabled.
- Fixed an issue where the applet's icon was missing (displaying as a blank sheet) in the Plasma Widget Explorer.
- Fixed missing localization (translations not loading) for users installing the pre-built `.plasmoid` package.

## [1.0.1] - 2026-03-03

### Changed
- Increased minimum Plasma API requirement to 6.5 in metadata.
- Removed animations for tooltip resizing to ensure instant and smoother transitions.

### Fixed
- **Plasma 6.6 Compatibility**: Fixed tooltip visibility, missing window management highlights, and icon clipping bugs introduced by Wayland panel rendering changes.
- Resolved a bug where live thumbnails would become stuck on the previously hovered window in single-window tooltips.

## [1.0.0] - 2026-02-19
### Added
- Initial release as Fancy Tasks NG (Next Generation), a modernized fork of Fancy Tasks / Fancy Tasks Plus.
- Full Russian localization context.

### Changed
- Fully adapted and modernized codebase for KDE Plasma 6.5+.
- Replaced outdated PlasmaComponents with QtQuick.Controls to fix UI coloring issues (e.g. black buttons in configuration dialogs).
- Refactored configuration pages to use `KCMUtils.SimpleKCM` resolving graphical scene errors and switching lag.
- Redesigned tooltip system to align with the native Plasma 6 component styles.
- General backend modernization, removing legacy code.
