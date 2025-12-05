
class LRUCache
  def initialize(capacity)
    @capacity = capacity
    @store = {} # Hash зберігає порядок вставки
  end

  # Отримати значення і оновити його пріоритет
  def get(key)
    return nil unless @store.key?(key)

    # Алгоритм LRU: видаляємо і вставляємо знову, щоб елемент став "останнім" 
    value = @store.delete(key)
    @store[key] = value
    
    puts "    [CACHE] Дані взято з пам'яті: #{key}"
    value
  end

  # Записати значення
  def put(key, value)
    # Якщо ключ вже є — видаляємо, щоб оновити
    @store.delete(key)
    @store[key] = value

    # Перевірка ліміту
    if @store.size > @capacity
      deleted_key = @store.keys.first
      @store.shift # Видаляє найперший (найстаріший) елемент
      puts "    [CLEAN] Кеш переповнений! Видаляємо старе: #{deleted_key}"
    end
  end

  def inspect
    @store.keys.to_s
  end
end

# --- Сервіс, який використовує кеш ---
class CurrencyBank
  def initialize
    # Ми використовуємо композицію: Банк МАЄ Кеш.
    # Ліміт 3 валюти.
    @cache = LRUCache.new(3)
  end

  def get_rate(currency)
    # 1. Спочатку питаємо у кеша
    if (cached_rate = @cache.get(currency))
      return cached_rate
    end

    # 2. Якщо в кеші немає — робимо "важку" роботу
    puts "  [WEB] Роблю запит до банку для #{currency}..."
    sleep(1) # Імітація затримки
    rate = rand(30.0..45.0).round(2)

    # 3. Записуємо результат у кеш на майбутнє
    @cache.put(currency, rate)
    
    puts "  [OK] Отримано і збережено: #{rate}"
    rate
  end
end

# --- Демонстрація  ---

bank = CurrencyBank.new

puts "=== 1. Запитуємо USD, EUR, GBP (кеш заповнюється) ==="
bank.get_rate("USD")
bank.get_rate("EUR")
bank.get_rate("GBP")

puts "\n=== 2. Повторний запит USD (має бути миттєво з кешу) ==="
# USD був першим, але ми його зараз оновили, тому він став "свіжим"
bank.get_rate("USD") 

puts "\n=== 3. Запитуємо нову валюту PLN (хтось має вилетіти) ==="

bank.get_rate("PLN")

puts "\n=== 4. Перевірка: чи пам'ятає EUR? (Має робити новий запит) ==="
bank.get_rate("EUR")