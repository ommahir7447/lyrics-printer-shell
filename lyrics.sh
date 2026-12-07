#!/bin/bash

# Load the API token from config.sh (git-ignored) if it exists
[ -f ./config.sh ] && source ./config.sh

# Check the tools this script needs
for cmd in curl jq; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "❌ '$cmd' is not installed. Install it with: sudo apt install $cmd"
    exit 1
  fi
done

if [ -z "$GENIUS_ACCESS_TOKEN" ] || [ "$GENIUS_ACCESS_TOKEN" = "paste-your-genius-access-token-here" ]; then
  echo "❌ No Genius API token found."
  echo "   Run: cp config.example.sh config.sh   and paste your token into config.sh"
  exit 1
fi

echo "🎵 SONG LYRICS PRINTER 🎵"
echo "------------------------"

read -p "Enter Song Name   : " SONG
read -p "Enter Artist Name : " ARTIST

if [ -z "$SONG" ] || [ -z "$ARTIST" ]; then
  echo "❌ Song or Artist cannot be empty"
  exit 1
fi

# Normalize input (case-insensitive)
SONG_NORM=$(echo "$SONG" | tr '[:upper:]' '[:lower:]')
ARTIST_NORM=$(echo "$ARTIST" | tr '[:upper:]' '[:lower:]')

ENC_SONG=$(printf '%s' "$SONG_NORM" | jq -sRr @uri)
ENC_ARTIST=$(printf '%s' "$ARTIST_NORM" | jq -sRr @uri)

echo ""
echo "🔍 Searching song metadata on Genius..."

# Genius API search (for Hindi + worldwide support)
GENIUS_RESPONSE=$(curl -s \
  -H "Authorization: Bearer $GENIUS_ACCESS_TOKEN" \
  -H "User-Agent: lyrics-printer/1.0" \
  "https://api.genius.com/search?q=$(printf '%s' "$SONG $ARTIST" | jq -sRr @uri)")

SONG_URL=$(echo "$GENIUS_RESPONSE" | jq -r '.response.hits[0].result.url')

if [ "$SONG_URL" = "null" ] || [ -z "$SONG_URL" ]; then
  echo "❌ Song not found on Genius"
  exit 1
fi

echo "✔ Song found on Genius"
echo "🔗 $SONG_URL"

echo ""
echo "📥 Fetching lyrics from lyrics database..."

# Lyrics API (reliable text source)
LYRICS_RESPONSE=$(curl -s "https://api.lyrics.ovh/v1/$ENC_ARTIST/$ENC_SONG")

if echo "$LYRICS_RESPONSE" | grep -qi "not found"; then
  echo "❌ Lyrics not found in free lyrics database"
  echo "ℹ️ Genius page uses dynamic JavaScript content"
  exit 1
fi

LYRICS=$(echo "$LYRICS_RESPONSE" | jq -r '.lyrics')

echo ""
echo "📜 LYRICS"
echo "------------------------------------"
echo "$LYRICS"
echo "------------------------------------"
