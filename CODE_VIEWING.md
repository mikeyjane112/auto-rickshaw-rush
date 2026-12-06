# How to view and edit this code in a browser

Same split as Chai Stall Puzzle — three different tools,
three different jobs. Full version with screenshots-level
detail is in `../chai-stall-puzzle/CODE_VIEWING.md`; this
is the short version for this repo.

## 1. VS Code Web — the code viewer / editor

**VS Code Web = vscode.dev.** VS Code in a browser tab.
No install. Read, edit, commit and push from any computer
or phone.

Once this repo is on GitHub:

1. Push the repo (commands below).
2. Open the repo page on github.com.
3. Press **`.` (full stop key)**. The page becomes VS Code
   in the browser, with the repo open. Or change the URL:
   `github.com/<you>/auto-rickshaw-rush`
   → `github.dev/<you>/auto-rickshaw-rush`
4. Browse `scripts/` on the left, click any `.gd` file.
5. Edit, then commit + push from the Source Control icon.

**What you cannot do there:** run the Godot game. VS Code
Web cannot run Godot and cannot build an Android APK. For
that you need Godot itself, or a CI build (below).

Right now this code only exists in this workspace
(`~/workspace/games/auto-rickshaw-rush/`). VS Code Web
cannot see it until it is pushed to GitHub.

## 2. Codemagic — NOT a code viewer

**Codemagic = a build server (CI/CD) for mobile apps.**
Connect a GitHub repo, it builds the app in the cloud,
you download an APK / AAB / IPA. That is all it does.

- **For:** Flutter / React Native / native Android / iOS
  builds. Push code → Codemagic builds it → download the
  app file.
- **NOT for:** viewing code, editing code, running a game
  in the browser.
- **NOT a Godot builder by default.** Codemagic has no
  built-in Godot workflow. You *can* make it build a Godot
  game with a custom script (install Godot + export
  templates, run `godot --headless --export-release`), but
  that is a custom setup job, only worth doing once the
  game actually runs in Godot locally. Do not set it up yet.
- For Godot, the natural CI later is GitHub Actions with
  a Godot export step — also a later job, not a v1 job.

**Rule of thumb:** VS Code Web = read/edit code. Godot =
run/test the game. Codemagic = build the installable app
file, later, when there is a game worth installing.

## 3. Push it first — the exact commands

Create an **empty** repo on GitHub called
`auto-rickshaw-rush` (do not add a README / .gitignore /
licence there — this repo already has them), then:

```bash
cd ~/workspace/games/auto-rickshaw-rush
git remote add origin https://github.com/<your-username>/auto-rickshaw-rush.git
git branch -M main
git push -u origin main
```

GitHub will ask you to sign in. **Sign in in the browser /
with a Personal Access Token — never paste a password into
chat or into a terminal someone else can see.** Create a
token at GitHub → Settings → Developer settings → Personal
access tokens → Tokens (classic), with `repo` scope, and
use it as the password when pushing. Store it in a password
manager, not in chat.

After the push, open
`https://github.com/<your-username>/auto-rickshaw-rush`
and press `.` — you are editing the game in VS Code Web.

## Checklist

- [ ] Create empty `auto-rickshaw-rush` repo on GitHub
- [ ] Push (commands above) — nothing pushed yet, on purpose
- [ ] Press `.` on the GitHub repo page → VS Code Web opens
- [ ] Install Godot 4.4+ on a computer to actually run the game
- [ ] Codemagic: ignore for now; revisit at Android export time
- [ ] Build Chai Stall Puzzle first — this runner is the second bet
