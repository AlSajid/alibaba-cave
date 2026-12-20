<div align="center">

```
        ___________        
     __/  .  :  .  \__     
    /  :    ___    :  \    
   |  .    |###|    .  |   
   |  .    |###|    .  |   
~~~|_______|###|_______|~~~
```

# Alibaba &mdash; the cave of the forty thieves

*A hidden cave for your Windows treasures, that opens only to the magic words.*

**Open, Sesame!**

</div>

---

## 📜 The tale

> Long ago, in a town of old Persia, there lived a poor woodcutter named **Ali Baba**.
>
> One day, while gathering wood in the forest, he saw forty horsemen ride up to a great
> rock. Their captain stood before it and cried: **"Open, Sesame!"** and the rock rolled
> aside, revealing a cave filled with gold, silk and jewels. When the thieves rode away,
> the captain cried **"Close, Sesame!"** and the rock sealed itself again.
>
> Ali Baba spoke the magic words, took a little gold, and went home a happy man.
>
> His greedy brother **Cassim** heard of it and hurried to the cave. He remembered how to
> get in, but in his excitement over the treasure he **forgot the words that open the
> rock**. "Open, Barley!" he cried. "Open, Wheat!" The rock did not move. And when the
> forty thieves returned, they found him there...
>
> &mdash; *from "Ali Baba and the Forty Thieves", One Thousand and One Nights*

**Alibaba** brings that cave to your computer. It carves a hidden folder that seals itself
behind a rock door, and only the magic words you choose will roll the rock aside.
Forget them, and you share Cassim's fate.

---

## 💎 What it does

- **Carves a cave.** The first run creates a folder called `Cave` next to the script. Put your treasures in it.
- **Close, Sesame!** Seals the cave: the folder is hidden and disguised as a Windows Control Panel shortcut.
- **Open, Sesame!** Speak the magic words and the rock rolls aside.
- **Never writes your magic words down.** Only a salted SHA-256 fingerprint of them is kept, in a hidden `Alibaba.key` file. Opening the script in Notepad reveals nothing.
- **Masked input.** Your words appear as `••••` while you type.
- **Three tries only.** After three wrong attempts, the stranger is driven away.
- **A proper console app.** One clean screen at a time, a gold-framed header, arrow-key menus and a drawing of the rock door, open or sealed.

### A peek inside

```
  ╭────────────────────────────────────────────────────────────╮
  │ ◆ Alibaba · the cave of the forty thieves                  │
  ╰────────────────────────────────────────────────────────────╯

           ___________
        __/  .  :  .  \__
       /  :    ___    :  \
      |  .    |###|    .  |
      |  .    |###|    .  |
   ~~~|_______|###|_______|~~~

  The rock door is sealed.

  Halt, traveller! Only the magic words can move this rock.

  Speak the magic words
  ╭────────────────────────────────────────────────────────────╮
  │ ❯ ••••••                                                   │
  ╰────────────────────────────────────────────────────────────╯
  Enter to speak · Esc to walk away
```

---

## 🧭 User guide

### Requirements

- Windows 10 or 11
- Windows PowerShell 5.1, which comes built into Windows
- **Windows Terminal** for the full look with rounded frames and symbols. It is the default on Windows 11. In the older console window, Alibaba uses plain `+--+` frames instead.

### Getting started

1. Download **`Alibaba.bat`** and put it in the folder where you want your cave.
2. **Double-click** it. A folder called `Cave` appears next to it.
3. Put your files in `Cave`.

> **Download tip:** use *Code → Download ZIP*, or open `Alibaba.bat` and click *Download raw file*.
> Don't copy and paste the code into Notepad: Windows batch files need Windows line endings to run correctly.

### Sealing the cave: *Close, Sesame!*

1. Double-click `Alibaba.bat`.
2. Choose **Close, Sesame!** with the ↑/↓ arrow keys and Enter, or press **1**.
3. **The first time only**, choose your magic words and whisper them once more to confirm.
4. The rock rolls into place. The `Cave` folder disappears from view.

### Opening the cave: *Open, Sesame!*

1. Double-click `Alibaba.bat`.
2. Speak your magic words and press Enter.
3. The rock rolls aside, and the `Cave` folder is back.

You have **three tries**. Remember Cassim.

### The menu, when the cave is open

| Choice | Key | What happens |
|---|---|---|
| **Close, Sesame!** | `1` | Seal the cave and leave |
| **Step inside** | `2` | Open the cave in File Explorer |
| **Walk away** | `3` or `Esc` | Leave without sealing. The rock stays **open**. |

### Changing your magic words

1. Open the cave with your current words.
2. Delete the hidden file `Alibaba.key` next to the script. In File Explorer, turn on
   *View → Show → Hidden items* first, or run `del /a:h Alibaba.key` in that folder.
3. Run the script and choose **Close, Sesame!**. You'll be asked for new magic words.

### If you forget the magic words

Your treasure is not destroyed: the cave is only hidden. Open Command Prompt in the folder
that holds `Alibaba.bat` and run:

```bat
attrib -h -s "Control Panel.{21EC2020-3AEA-1069-A2DD-08002B30309D}"
ren "Control Panel.{21EC2020-3AEA-1069-A2DD-08002B30309D}" Cave
```

Then delete `Alibaba.key` and set new magic words the next time you seal the cave.

### Files

| File | What it is |
|---|---|
| `Alibaba.bat` | The cave keeper. This is the only file you need to download. |
| `Cave` | Your cave, when the rock is open. |
| `Control Panel.{21EC2020-...}` | Your cave, when the rock is sealed. It's hidden and disguised. |
| `Alibaba.key` | Hidden. A fingerprint of your magic words, not the words themselves. **Keep it next to the script.** |

### Troubleshooting

<details>
<summary><b>I moved the script, and now it says the magic words are lost</b></summary>
<br>

Move `Alibaba.key` along with it. The script, the key and the cave must always stay in the same folder.

</details>

<details>
<summary><b>It says "The rock will not move"</b></summary>
<br>

A file or File Explorer window inside the cave is still open. Close it, then choose **Close, Sesame!** again.

</details>

<details>
<summary><b>It says "Another cave named Cave already stands here"</b></summary>
<br>

A normal folder called `Cave` is in the way while your sealed cave is hidden. Rename or move that folder, then open your cave.

</details>

<details>
<summary><b>The frames look like plain <code>+</code> and <code>-</code> characters</b></summary>
<br>

You're in the older console window. Run Alibaba from **Windows Terminal** to get the rounded frames and symbols. It works the same either way.

</details>

<details>
<summary><b>Can I have more than one cave?</b></summary>
<br>

Yes. Put a copy of `Alibaba.bat` in another folder. Each folder gets its own cave and its own magic words.

</details>

---

## ⚠️ A word of warning

Alibaba **hides** your cave. It does **not encrypt** it. Anyone who knows the trick can roll
the rock aside with the two commands above. It's a fun bit of Arabian Nights magic, so
please don't use it for anything that truly needs protecting. For that, use proper
encryption.

---

## 🏺 Credits

- Built on the classic *folder locker* batch script that has long been shared around the internet.
- The Alibaba theme, story and dialogue were added in 2017.
- Rewritten in 2026 as a full console app: magic words stored only as a fingerprint, masked input, arrow-key menus and the rock-door drawing.
- The tale: *Ali Baba and the Forty Thieves*, from *One Thousand and One Nights*.

<div align="center">

*"Open, Sesame!"*

</div>
