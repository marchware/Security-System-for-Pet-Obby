# 🛡️ Game Security & Server Lifecycle Systems

A collection of professional backend scripts designed to handle secure player progression, anti-exploit sanity checks, and seamless server maintenance reboots. 

This repository showcases how I manage game state integrity and protect the server-client network from malicious activities.

---

### 🌟 Key Features

* **Anti-Exploit Sanity Checks (Anti-Teleport/Speed)**: Monitors the time gap between stage completions (`stageUpdate`). If a player triggers stages too fast (less than 0.15 seconds) or cheats the progression system, the script automatically kicks them (`ruh oh` errors).
* **Secure Economy & Progression**: All coin rewards and stage updates are calculated and validated strictly on the server side using **DataStore2**, preventing clients from spoofing currency values.
* **GamePass & Attribute Multipliers**: Features an automated reward scaling system that checks player attributes (like `isVIP` or `hasDoubleCoins`) to calculate precise payouts safely.
* **Seamless Soft Shutdown**: Integrates modified version of *SoftShutdown2*. When a game update rolls out, instead of disconnecting players, the server safely teleports them to a temporary location and returns them right back to their exact original position (`CFrame`).
* **World & Timer Logic**: Automatically tracks the exact time a player takes to finish a world, saves their high score (`bestTime`), and rewards them upon completion with visual feedback (confetti and notifications).

---

### 🛠️ How the Security Logic Works

1.  **Time-Based Verification**: Every time a client says they reached a new stage, the server checks `os.clock()` against their previous timestamp.
2.  **Pattern Detection**: The script tracks if the time between stages is perfectly identical across multiple checks, which usually indicates automated macro/script exploits.
3.  **Distance Validation**: Checks if a player tries to skips 5 or more stages at once, instantly kicking exploiters attempting to teleport straight to the finish line.

---

### 📂 Technical Stack

* **Language**: Luau.
* **Architecture**: Server-Side Security Handlers & Bindable Events.
* **Dependencies**: DataStore2 (for bulletproof saving), TeleportService, RunService.

---

*Part of my 6-year journey as a Roblox Software Engineer (2021 - 2026), focusing on creating secure, exploiter-free environments for large-scale games.*
