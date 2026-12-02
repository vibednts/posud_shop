module ApplicationHelper
  # код => [символ, формат виводу]
  CURRENCY_FORMATS = {
    "USD" => [ "$", "%u%n" ],
    "EUR" => [ "€", "%u%n" ],
    "GBP" => [ "£", "%u%n" ],
    "PLN" => [ "zł", "%n %u" ],
    "CHF" => [ "CHF", "%u %n" ],
    "CZK" => [ "Kč", "%n %u" ],
    "CAD" => [ "CA$", "%u%n" ]
  }.freeze
  CURRENCIES = ([ "UAH" ] + CURRENCY_FORMATS.keys).freeze

  def rating_stars(value)
    full = value.to_f.round.clamp(0, 5)
    ("★" * full) + ("☆" * (5 - full))
  end

  def product_picture(product)
    if product.image.attached?
      image_tag product.image, alt: product.name, loading: "lazy"
    else
      content_tag(:span, product.brand.presence || product.name, class: "no-photo")
    end
  end

  def current_currency
    code = session[:currency]
    CURRENCIES.include?(code) ? code : "UAH"
  end

  # currency: "UAH" примусово показує гривні (кошик, замовлення)
  def format_price(value, currency: current_currency)
    rate = currency == "UAH" ? nil : PrivatbankRates.sale(currency)

    if rate
      unit, format = CURRENCY_FORMATS.fetch(currency)
      "≈ " + number_to_currency(value.to_d / rate, unit: unit, format: format,
                                delimiter: " ", precision: 2)
    else
      number_to_currency(value, unit: "₴", format: "%n %u", delimiter: " ", precision: 0)
    end
  end
end
