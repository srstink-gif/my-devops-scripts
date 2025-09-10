#!/bin/bash
# 1. Выводим заголовок и текущие дату и время
echo "--- ИНФОРМАЦИЯ О СИСТЕМЕ ---"
echo "Версия OS: $(cat /etc/os-release | grep PRETTY_NAME | awk -F= '{print $2}' | tr -d '"')"
echo
echo "=== СТАТУС СЕРВЕРА $(hostname) ==="
echo "Дата и время: $(date)"
echo

# 2. Выводим IP-адрес
echo "--- СЕТЬ ---"
echo "IP-адрес:"
ip a | grep "inet " | grep -v "127.0.0.1" | awk '{print $2}'
echo

# 3. Выводим и анализируем загрузку CPU и памяти
echo "--- РЕСУРСЫ ---"
echo "Загрузка CPU и памяти:"
echo "CPU: $(top -bn1 | grep "Cpu(s)" | awk '{print $2}')%"

# Получаем значения памяти для проверки
MEM_FREE=$(free -m | grep Mem | awk '{print $4}')
MEM_TOTAL=$(free -m | grep Mem | awk '{print $2}')
echo "Память: свободно $MEM_FREE MB из $MEM_TOTAL MB"

# Проверяем условие: если свободной памяти меньше 100 МБ -> предупреждение
if [ $MEM_FREE -lt 100 ]; then
    echo -e "${YELLOW}ВНИМАНИЕ: Свободной памяти осталось меньше 100 МБ!${NC}"
else
    echo -e "${GREEN}Память в норме.${NC}"
fi
echo

# Проверяем свободное место на сервере
echo "--- СВОБОДНОЕ МЕСТО НА СЕРВЕРЕ ---"
df -h 
echo

# 4. Ищем 5 самых "прожорливых" процессов
echo "--- ТОП-5 ПРОЦЕССОВ ПО ПОТРЕБЛЕНИЮ ПАМЯТИ ---"
ps aux --sort=-%mem | head -n 6
echo

# 5. Проверяем статус SSH-сервера ГЛУБЖЕ
echo "--- СЛУЖБЫ ---"
echo "Статус SSH:"

# Проверяем, что служба активна И слушает порт 22
if systemctl is-active ssh > /dev/null 2>&1 && ss -tulpn | grep ":22 " > /dev/null 2>&1; then
    echo -e "${GREEN}Активен и слушает порт 22.${NC}"
else
    echo -e "${RED}КРИТИЧЕСКАЯ ОШИБКА: SSH не работает или не слушает порт!${NC}"
fi
echo
