# MuseScore4-TAB-Ring
"Let Ring" plugin for fretted instruments in MuseScore 4

![01](https://github.com/yonah-ag/MuseScore4-TAB-Ring/blob/main/Pics/TABRingUI.png)

### License

Copyright (C) 2026 yonah_ag

This program is free software; you can redistribute it or modify it under the terms of the GNU General Public License version 3 as published by the Free Software Foundation and appearing in the LICENSE file.  

### Installation

Close MuseScore.<br>
<br>
Create a sub-folder in your MuseScore 4 plugins folder. (Suggested name TAB Ring).<br>
Download TABRing4.qml and TABRing4.png to this new sub-folder.<br>
<br>
Open MuseScore and go to Plugins > Manage plugins.<br>
Select TAB Ring and choose Enable.

### Using TAB Ring

TAB Ring extends note playback (sustain) until there is another note on the same string - just like playback on a physical guitar.<br>
It accomplishes this by adding tied notes to chords in a dedicated tablature stave: the TAB Ring stave.
<ul>
<li>The main stave provides the viewable TAB score but is muted to avoid playback
<li>The hidden TAB Ring stave provides all playback
<li>Sustain of any note can be stopped by using <b>$</b> stave texts in the TAB Ring stave
</ul>
