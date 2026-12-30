# MuseScore4-TAB-Ring
"Let Ring" plugin for fretted instruments in MuseScore 4

![01](https://github.com/yonah-ag/MuseScore4-TAB-Ring/blob/main/Pics/TABRingUI.png)

### License

Copyright (C) 2026 yonah_ag

This program is free software; you can redistribute it or modify it under the terms of the GNU General Public License version 3 as published by the Free Software Foundation and appearing in the LICENSE file.  

### Installation

<i>As with all MuseScore plugins, it is a good idea to inspect the code for possible malware before using it.</i>

<ul>
<li>Close MuseScore.
<li>Create a sub-folder in your MuseScore 4 plugins folder, (suggested name TAB Ring).
<li>Download <b>TABRing4.qml</b> and <b>TABRing4.png</b> to this new sub-folder.
<li>Open MuseScore and go to Plugins > Manage plugins.
<li>Select TAB Ring and choose Enable.
</ul>


### What TAB Ring does

TAB Ring extends note playback (sustain) until there is another note on the same string - just like playback on a physical guitar. It accomplishes this by adding tied notes to chords in a dedicated tablature stave: the TAB Ring stave.
<ul>
<li>The main stave provides the viewable score but is muted to avoid playback.
<li>The hidden TAB Ring stave provides all playback.
<li>Sustain of any note can be stopped by using <b>$</b> stave texts in the TAB Ring stave.
</ul>

### Stave Setup

<ul>
<li>The first stave is assumed to be the main score stave and is left untouched by the plugin.
<li>A tablature stave is required to show which notes are played on which strings.<br>
This would typically be the first stave but this is not strictly necessary.
<li>A second tablature stave is required for TAB Ring processing.<br>
This must be the 2nd, 3rd or 4th stave in the score and <b>must not</b> be a linked stave.
<li>Any other staves can be included.
</ul>

### Using the Plugin

The plugin works with a selection of measures on the TAB Ring stave or all measures if none are selected.
<ul>
<li>Enter notes into the TAB Ring stave either manually or by copy/paste from the another stave.<br>
<li>Specify the stave to be processed and the voice within that stave.<br>
<li>Press the <b>Process</b> button.
</ul>

### Reducing sustain duration

<ul>
<li>Use stave text starting with <b>$</b> to list strings where the sustain should be stopped.
<li>This can be useful when there is a change of chord and some strings cannot be held down whilst open strings can continue to ring.
<li>Example (below) <b>$23</b> stops sustain on strings 2 and 3.
</ul>

![02](https://github.com/yonah-ag/MuseScore4-TAB-Ring/blob/main/Pics/TabRingX01.png)

### Version History

<table>
<tr><td>1.0.1<td>30 Dec 2026</td><td>Create ring notes as hidden</tr>
<tr><td>1.0.0<td>27 Dec 2026</td><td>Initial Release</tr>
</table>
