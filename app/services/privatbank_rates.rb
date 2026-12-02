require "net/http"
require "json"

# Курси валют з архіву ПриватБанку на сьогоднішню дату.
# Для кожної валюти беремо курс продажу ПриватБанку (saleRate),
# а якщо його немає — офіційний курс НБУ (saleRateNB).
# Якщо API недоступне, ціни показуються в гривнях.
class PrivatbankRates
  BASE_URL = "https://api.privatbank.ua/p24api/exchange_rates".freeze
  CURRENCIES = %w[USD EUR GBP PLN CHF CZK CAD].freeze
  DAYS_BACK = 3
  CACHE_KEY = "privatbank_archive".freeze
  EMPTY = { date: nil, rates: {} }.freeze

  # скільки гривень коштує 1 одиниця валюти, або nil
  def self.sale(code)
    snapshot[:rates][code]
  end

  # дата, на яку взято курси
  def self.date
    snapshot[:date]
  end

  def self.snapshot
    cached = Rails.cache.read(CACHE_KEY)
    return cached if cached

    data = load_snapshot
    # невдачу кешуємо на 5 хвилин, щоб не стукати в API при кожній ціні
    Rails.cache.write(CACHE_KEY, data || EMPTY, expires_in: data ? 1.hour : 5.minutes)
    data || EMPTY
  end

  def self.load_snapshot
    (0..DAYS_BACK).each do |days_ago|
      day = Date.current - days_ago
      rates = parse(fetch_day(day))
      return { date: day, rates: rates } if rates.present?
    end
    nil
  rescue StandardError => e
    Rails.logger.warn("PrivatbankRates: #{e.class}: #{e.message}")
    nil
  end

  def self.fetch_day(day)
    uri = URI("#{BASE_URL}?json&date=#{day.strftime('%d.%m.%Y')}")
    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true,
                               open_timeout: 3, read_timeout: 5) do |http|
      http.get(uri.request_uri)
    end
    raise "HTTP #{response.code}" unless response.is_a?(Net::HTTPSuccess)

    response.body
  end

  # розбирає JSON-відповідь у хеш { "USD" => 41.85, ... }
  def self.parse(body)
    JSON.parse(body).fetch("exchangeRate", []).each_with_object({}) do |row, result|
      code = row["currency"]
      next unless CURRENCIES.include?(code)

      value = row["saleRate"] || row["saleRateNB"]
      result[code] = BigDecimal(value.to_s) if value
    end
  end
end
