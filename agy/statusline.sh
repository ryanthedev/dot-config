#!/usr/bin/env bash
# Antigravity CLI (agy) statusLine — renders one line beneath the prompt box:
#
#    Gemini 4 Argon (Medium)  ·   84k/1M (14%)  ·  6% (6d)  ·  plan
#             model                 context          quota        mode
#
# Reads the session JSON on stdin (Antigravity CLI statusLine schema).
# Colors are Tokyo Night truecolor SGR matching ~/.config/claude/statusline.sh.
# macOS /bin/bash 3.2 safe — Nerd Font glyphs are built from raw UTF-8 bytes
# (no $'\u' escapes), and no associative arrays or bash 4+ parameter expansion.
#
# WIDTH: reads .terminal_width from stdin JSON (fallback ${COLUMNS:-80}).
# Segments are dropped, lowest priority first (DROP_ORDER), until the line fits.
# Widths are tracked per-segment in visible cells so SGR escapes and multi-byte
# glyphs are never miscounted.
input=$(cat)
[ -z "$input" ] && exit 0

esc=$'\033'; R="${esc}[0m"
GREEN="${esc}[38;2;158;206;106m"   # #9ece6a — low usage
BLUE="${esc}[38;2;122;162;247m"    # #7aa2f7 — model / plan
PEACH="${esc}[38;2;224;175;104m"   # #e0af68 — medium usage / auto
RED="${esc}[38;2;247;118;142m"     # #f7768e — high usage
FG="${esc}[38;2;192;202;245m"      # #c0caf5 — values
DIM="${esc}[38;2;86;95;137m"       # #565f89 — separators / secondary
SEP=" ${DIM}\xc2\xb7${R} "         # " · "

# Nerd Font glyphs as raw UTF-8 bytes (Font Awesome codepoints).
CHIP=$(printf '\xef\x8b\x9b')      # U+F2DB microchip (model)
GAUGE=$(printf '\xef\x83\xa4')     # U+F0E4 tachometer (context)
sep=$(printf "$SEP")

SEP_W=3        # rendered cells of " · "
GLYPH_W=2      # assume double-width glyphs; over-counting only hides sooner
PAD=2          # right-edge breathing room

# Lowest priority first. Context and quota are never dropped.
DROP_ORDER="mode model"

fmt_tokens() {
  local n=$1
  if [ "$n" -ge 999500 ]; then
    local tenths=$(( (n + 50000) / 100000 ))
    local whole=$(( tenths / 10 ))
    local frac=$(( tenths % 10 ))
    if [ "$frac" -eq 0 ]; then
      printf '%sM' "$whole"
    else
      printf '%s.%sM' "$whole" "$frac"
    fi
  elif [ "$n" -ge 1000 ]; then
    printf '%sk' "$(( (n + 500) / 1000 ))"
  else
    printf '%s' "$n"
  fi
}

model=""
cur_tok=""
ctx_size=0
ctx_pct=""
cycle_mode=""
term_w=0
quota_text=""
quota_w=0

while IFS=$'\x1f' read -r tag f1 f2 f3 f4 f5 f6 _rest; do
  case "$tag" in
    M)
      model="$f1"
      cur_tok="$f2"
      ctx_size="${f3:-0}"
      ctx_pct="$f4"
      cycle_mode="$f5"
      term_w="${f6:-0}"
      ;;
    Q)
      qlabel="$f1"
      qpct="${f2:-0}"
      qreset="$f3"
      qcol=$GREEN; [ "$qpct" -ge 50 ] && qcol=$PEACH; [ "$qpct" -ge 80 ] && qcol=$RED
      if [ -n "$qlabel" ]; then
        item="${FG}${qlabel}${R} ${qcol}${qpct}%${R}"
        item_w=$(( ${#qlabel} + 1 + ${#qpct} + 1 ))
      else
        item="${qcol}${qpct}%${R}"
        item_w=$(( ${#qpct} + 1 ))
      fi
      if [ -n "$qreset" ]; then
        item="${item} ${DIM}(${qreset})${R}"
        item_w=$(( item_w + 1 + 1 + ${#qreset} + 1 ))
      fi
      if [ -n "$quota_text" ]; then
        quota_text="${quota_text} ${item}"
        quota_w=$(( quota_w + 1 + item_w ))
      else
        quota_text="$item"
        quota_w=$item_w
      fi
      ;;
  esac
done < <(printf '%s' "$input" | jq -r '
  def fmt_label:
    sub("^(gemini|claude)-"; ""; "i")
    | sub("(^|[-_])weekly$"; ""; "i")
    | if . == "daily" then "day"
      elif . == "hourly" then "1h"
      else . end;

  def fmt_reset:
    if (type == "number") and . > 0 then
      if . >= 86400 then "\((. / 86400) | floor)d"
      elif . >= 3600 then "\((. / 3600) | floor)h"
      elif . >= 60 then "\((. / 60) | floor)m"
      else "\(floor)s"
      end
    else "" end;

  def model_label:
    (.model.display_name // "") as $dn
    | (.model.effort // "") as $ef
    | if $dn == "" then ""
      elif ($ef != "") and (($dn | ascii_downcase | contains($ef | ascii_downcase)) | not)
        then "\($dn) (\($ef))"
      else $dn end;

  def cur_tokens:
    if .context_window == null then ""
    else
      (((.context_window.current_usage.input_tokens // 0)
        + (.context_window.current_usage.cache_creation_input_tokens // 0)
        + (.context_window.current_usage.cache_read_input_tokens // 0)) as $cu
       | if $cu > 0 then $cu else (.context_window.total_input_tokens // 0) end
       | floor | tostring)
    end;

  (
    [
      "M",
      model_label,
      cur_tokens,
      ((.context_window.context_window_size // 0) | floor | tostring),
      (if (.context_window.used_percentage | type) == "number"
       then (.context_window.used_percentage | round | tostring)
       else "" end),
      (.cycle_mode // ""),
      ((.terminal_width // 0) | floor | tostring),
      "_"
    ] | join("\u001f")
  ),
  (
    (.quota // {}) | to_entries[]
    | select((.key | ascii_downcase | test("(^|[-_])3p($|[-_])")) | not)
    | select((.value.disabled // false) != true)
    | select((.value.remaining_fraction | type) == "number")
    | [
        "Q",
        (.key | fmt_label),
        ((((1 - .value.remaining_fraction) * 100) | round | if . < 0 then 0 elif . > 100 then 100 else . end) | tostring),
        (.value.reset_in_seconds | fmt_reset),
        "_"
      ] | join("\u001f")
  )
' 2>/dev/null)

# name / rendered text / cell width, in display order.
names=(); texts=(); widths=()
addseg() { names+=("$1"); texts+=("$2"); widths+=("$3"); }

# 1. Model
if [ -n "$model" ]; then
  addseg model "${BLUE}${CHIP}${R} ${FG}${model}${R}" $((GLYPH_W + 1 + ${#model}))
fi

# 2. Context size (never dropped)
if [ -n "$cur_tok" ]; then
  cur_fmt=$(fmt_tokens "$cur_tok")
  ctx_text="$cur_fmt"
  if [ "$ctx_size" -gt 0 ]; then
    size_fmt=$(fmt_tokens "$ctx_size")
    ctx_text="${ctx_text}/${size_fmt}"
  fi
  p=0
  if [ -n "$ctx_pct" ]; then
    p=$ctx_pct
    ctx_text="${ctx_text} (${p}%)"
  fi
  col=$GREEN; [ "$p" -ge 50 ] && col=$PEACH; [ "$p" -ge 80 ] && col=$RED
  addseg context "${col}${GAUGE}${R} ${col}${ctx_text}${R}" $((GLYPH_W + 1 + ${#ctx_text}))
fi

# 3. Usage / Quota (never dropped)
if [ -n "$quota_text" ]; then
  addseg quota "$quota_text" "$quota_w"
fi

# 4. Mode (lowest priority)
if [ -n "$cycle_mode" ]; then
  case "$cycle_mode" in
    plan)         mcol=$BLUE ;;
    auto)         mcol=$PEACH ;;
    accept-edits) mcol=$DIM ;;
    *)            mcol=$DIM ;;
  esac
  addseg mode "${mcol}${cycle_mode}${R}" "${#cycle_mode}"
fi

alive=(); for i in "${!names[@]}"; do alive[$i]=1; done

line_width() {
  local t=0 n=0 i
  for i in "${!names[@]}"; do
    [ "${alive[$i]}" = 1 ] || continue
    t=$((t + ${widths[$i]})); n=$((n + 1))
  done
  [ "$n" -gt 1 ] && t=$((t + SEP_W * (n - 1)))
  printf '%s' "$t"
}

if [ -z "$term_w" ] || [ "$term_w" -le 0 ] 2>/dev/null; then
  term_w=${COLUMNS:-80}
fi
budget=$(( term_w - PAD ))

for name in $DROP_ORDER; do
  [ "$(line_width)" -le "$budget" ] && break
  for i in "${!names[@]}"; do
    [ "${names[$i]}" = "$name" ] && alive[$i]=0
  done
done

out=""; first=1
for i in "${!names[@]}"; do
  [ "${alive[$i]}" = 1 ] || continue
  [ "$first" = 1 ] || out+="$sep"
  out+="${texts[$i]}"; first=0
done
printf '%s' "$out"
