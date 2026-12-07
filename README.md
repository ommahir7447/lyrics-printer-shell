# 🎵 Lyrics Printer (Shell Script)

A command-line lyrics finder written in **Bash** on **Kali Linux**.
Type a song name and an artist, and the script looks the song up on the
**Genius API**, then prints the full lyrics right in your terminal.

> Unix & Shell Scripting project · 5th semester · 2025

## What it shows

- Reading user input in Bash (`read -p`) and validating it
- Calling REST APIs from the shell with `curl` (with an `Authorization: Bearer` header)
- Parsing JSON with `jq` and URL-encoding text with `jq @uri`
- Text handling with `tr`, `grep` and pipes
- Keeping secrets out of the code (`config.sh` is git-ignored)

## Requirements

- Linux (tested on Kali Linux) or any system with Bash
- `curl` and `jq`

```bash
sudo apt install curl jq
```

## Setup

1. Create a free API client at <https://genius.com/api-clients> and copy its **access token**.
2. Make your config file and paste the token into it:

```bash
cp config.example.sh config.sh
nano config.sh
```

## Usage

```bash
chmod +x lyrics.sh
./lyrics.sh
```

```
🎵 SONG LYRICS PRINTER 🎵
------------------------
Enter Song Name   : Perfect
Enter Artist Name : Ed Sheeran

🔍 Searching song metadata on Genius...
✔ Song found on Genius
📥 Fetching lyrics from lyrics database...

📜 LYRICS
------------------------------------
...
```

## How it works

1. Checks that `curl`, `jq` and an API token are available.
2. Reads the song and artist, lower-cases them and URL-encodes them.
3. Searches the Genius API to confirm the song exists and prints its Genius link.
4. Fetches the lyrics text from the free lyrics.ovh API and prints it.

## Files

| File | Purpose |
| --- | --- |
| `lyrics.sh` | The main script |
| `config.example.sh` | Template for your API token |
| `config.sh` | Your real token (not committed) |
