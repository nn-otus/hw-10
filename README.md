## ДЗ-10 Написать скрипт на языке Bash
Описание  
Написать скрипт для CRON, который раз в час будет формировать письмо и отправлять на заданную почту  

Необходимая информация в письме:  
+ Список IP адресов (с наибольшим кол-вом запросов) с указанием кол-ва запросов c момента последнего запуска скрипта;
+ Список запрашиваемых URL (с наибольшим кол-вом запросов) с указанием кол-ва запросов c момента последнего запуска скрипта;
+ Ошибки веб-сервера/приложения c момента последнего запуска;
+ Список всех кодов HTTP ответа с указанием их кол-ва с момента последнего запуска скрипта.
+ Скрипт должен предотвращать одновременный запуск нескольких копий, до его завершения.
+ В письме должен быть прописан обрабатываемый временной диапазон.

Вывод скрипта:  
```
root@u24srv10:~# ./simple_parser.sh access.log
LOG STATISTIC
-----------------------------------------
Start date-time:  1970-01-01
Finish date-time: 2025-08-24T10:08:38+00:00

Top 10 IPs
-----------------------------------------
     39 109.236.252.130
     36 212.57.117.19
     33 188.43.241.106
     17 217.118.66.161
     17 185.6.8.9
     16 95.165.18.146
     16 148.251.223.21
     12 62.210.252.196
     12 185.142.236.35
     12 162.243.13.195

Top 10 Requests
-----------------------------------------
    151 GET /
     61 POST /wp-login.php
     59 GET /wp-login.php
     57 POST /xmlrpc.php
     23 GET /robots.txt
     12 GET /favicon.ico
      9 GET /wp-includes/js/wp-embed.min.js?ver=5.0.4
      7 GET /1
      6 GET /wp-content/uploads/2016/10/robo5.jpg
      6 GET /wp-content/uploads/2016/10/robo4.jpg

Top Requests With Server Errors
-----------------------------------------
      1 POST /wp-content/uploads/2018/08/seo_script.php HTTP/1.1" 500
      1 GET /wp-includes/ID3/comay.php HTTP/1.1" 500
      1 GET /wp-content/plugins/uploadify/includes/check.php HTTP/1.1" 500

HTTP Codes
-----------------------------------------
    497 200
     95 301
     48 404
      7 400
      3 500
      2 499
      1 403
      1 304
root@u24srv10:~# bash new_parser.sh
LOG STATISTIC
-----------------------------------------
Start date-time:  1970-01-01
Finish date-time: 2025-08-24T10:08:47+00:00

Top 10 IPs
-----------------------------------------
     39 109.236.252.130
     36 212.57.117.19
     33 188.43.241.106
     17 217.118.66.161
     17 185.6.8.9
     16 95.165.18.146
     16 148.251.223.21
     12 62.210.252.196
     12 185.142.236.35
     12 162.243.13.195

Top 10 Requests
-----------------------------------------
    151 GET /
     61 POST /wp-login.php
     59 GET /wp-login.php
     57 POST /xmlrpc.php
     23 GET /robots.txt
     12 GET /favicon.ico
      9 GET /wp-includes/js/wp-embed.min.js?ver=5.0.4
      7 GET /1
      6 GET /wp-content/uploads/2016/10/robo5.jpg
      6 GET /wp-content/uploads/2016/10/robo4.jpg

Top Requests With Server Errors
-----------------------------------------
      1 POST /wp-content/uploads/2018/08/seo_script.php HTTP/1.1" 500
      1 GET /wp-includes/ID3/comay.php HTTP/1.1" 500
      1 GET /wp-content/plugins/uploadify/includes/check.php HTTP/1.1" 500

HTTP Codes
-----------------------------------------
    497 200
     95 301
     48 404
      7 400
      3 500
      2 499
      1 403
      1 304
sendmail: Server didn't like our AUTH LOGIN (500 AUTH available only with SSL or TLS)
root@u24srv10:~#
```
*Примечание: В скрипте указан фиктивный smtp-сервер

Задание для CRON
```
crontab -e
0 * * * * /bin/bash -l -c "/path/simple_parser.sh /path/access.log" >> /path/simple_parser.log 2>&1  
```
#### ДЗ-10 выполнено (без фактической отправки почтового сообщения)
