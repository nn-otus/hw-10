#!/usr/bin/env bash
# написать скрипт для CRON, который раз в час будет формировать письмо и отправлять на заданную почту

set -Eeuo pipefail
# set -x  # для дебага

#==================== Блок переменных ====================#

declare -ir tops=10
declare conf_dir="/tmp/.hw-10"
declare lock_file="$conf_dir"/parse_log.lock
declare prev_file="$conf_dir"/prev_date_time
declare recipient_email="${RECIPIENT_EMAIL:-you@example.com}" 
if [ -f "$lock_file" ]; then
  echo "Process running already. Lock file $lock_file exists"
  exit 1
fi

mkdir -p "$conf_dir"
touch "$lock_file"
touch "$prev_file"
trap 'rm -f "$lock_file"; exit $?' SIGINT SIGTERM ERR EXIT

log_file=${1:-"access.log"}
prev_date_time=${2:-''}
if [ -z "$prev_date_time" ]; then
  prev_date_time=$(cat "$conf_dir/prev_date_time" 2>/dev/null || true)
fi
if [ -z "$prev_date_time" ]; then
  prev_date_time="1970-01-01"
fi

curr_date_time=$(date --iso-8601=seconds)


line_number=1

function func_parser {
  tail +"$line_number" "$log_file"
}

prev_timestamp=$(date -d "$prev_date_time" +"%s")

while IFS= read -r log_entry; do
  ((line_number++))
  log_date_time=$(echo "$log_entry" | grep -E  '\[.*]' -o | head | tr -d "[]"  | sed 's/\// /g' | sed 's/:/ /')
  if [ -z "$log_date_time" ]; then
    continue
  fi
  log_timestamp=$(date -d "$log_date_time" +"%s")
  if [ -z "$log_timestamp" ]; then
    continue
  fi
  if [ -n "$prev_timestamp" ] && [ "$log_timestamp" -ge "$prev_timestamp" ]; then
    break
  fi
done < "$log_file"

# Собираем статистику в переменные
echo "LOG STATISTIC"
echo "-----------------------------------------"
echo "Start date-time:  $prev_date_time"
echo "Finish date-time: $curr_date_time"
echo
echo "Top $tops IPs"
echo "-----------------------------------------"
func_parser | awk '{print $1}' | uniq -c | sort -nr | head -n "$tops"

echo
echo "Top $tops Requests"
echo "-----------------------------------------"
func_parser | grep -E  '(GET|POST)\s/\S?+' -o | sort | uniq -c | sort -nr | head -n "$tops"

echo
echo "Top Requests With Server Errors"
echo "-----------------------------------------"
func_parser | grep -E  '(GET|POST).*(HTTP/[0-9].[0-9])" 5[0-9]{2}' -o | sort | uniq -c | sort -nr

echo
echo "HTTP Codes"
echo "-----------------------------------------"
func_parser | grep -E  '(GET|POST).*(HTTP/[0-9].[0-9])" [0-9]{3}' -o | awk '{print $4}' | sort | uniq -c | sort -nr

# Формируем письмо

TMPFILE=$(mktemp)
{
  echo "Report period: $prev_date_time -> $curr_date_time"
  echo
  # повторяем весь вывод, можно редактировать по желанию
  echo "LOG STATISTIC"
  echo "-----------------------------------------"
  echo "Start date-time:  $prev_date_time"
  echo "Finish date-time: $curr_date_time"
  echo
  echo "Top $tops IPs"
  echo "-----------------------------------------"
  func_parser | awk '{print $1}' | uniq -c | sort -nr | head -n "$tops"
  echo
  echo "Top $tops Requests"
  echo "-----------------------------------------"
  func_parser | grep -E  '(GET|POST)\s/\S?+' -o | sort | uniq -c | sort -nr | head -n "$tops"
  echo
  echo "Top Requests With Server Errors"
  echo "-----------------------------------------"
  func_parser | grep -E  '(GET|POST).*(HTTP/[0-9].[0-9])\" 5[0-9]{2}' -o | sort | uniq -c | sort -nr
  echo
  echo "HTTP Codes"
  echo "-----------------------------------------"
  func_parser | grep -E  '(GET|POST).*(HTTP/[0-9].[0-9])\" [0-9]{3}' -o | awk '{print $4}' | sort | uniq -c | sort -nr
} > "$TMPFILE"

# Отправляем письмо через sendmail 
SUBJECT="Log statistics: period ${prev_date_time} - ${curr_date_time}"
TO="To: ${recipient_email}"
FROM="From: log_parser@example.com"
DATE="Date: $(date -R)"
CONTENT_TYPE="Content-Type: text/plain; charset=utf-8"

{
  echo "$FROM"
  echo "$TO"
  echo "$DATE"
  echo "$SUBJECT"
  echo "$CONTENT_TYPE"
  echo
  cat "$TMPFILE"
} | /usr/sbin/sendmail -t

# Записываем prev_date_time для следующего запуска
echo "$curr_date_time" > "$prev_file"
rm -f "$lock_file"
trap - SIGINT SIGTERM ERR EXIT
