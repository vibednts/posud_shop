require "test_helper"
require "minitest/mock"

class PrivatbankRatesTest < ActiveSupport::TestCase
  BODY = {
    exchangeRate: [
      { currency: "USD", saleRateNB: 41.5, saleRate: 41.85 },
      { currency: "CAD", saleRateNB: 29.68 },
      { currency: "", saleRateNB: 27.01 },
      { currency: "JPY", saleRateNB: 0.27 }
    ]
  }.to_json

  test "беремо курс продажу ПриватБанку" do
    assert_equal BigDecimal("41.85"), PrivatbankRates.parse(BODY)["USD"]
  end

  test "якщо курсу банку немає, беремо курс НБУ" do
    assert_equal BigDecimal("29.68"), PrivatbankRates.parse(BODY)["CAD"]
  end

  test "зайві та порожні валюти ігноруються" do
    assert_equal %w[CAD USD], PrivatbankRates.parse(BODY).keys.sort
  end

  test "sale повертає курс зі знімка" do
    PrivatbankRates.stub(:snapshot, { date: Date.new(2026, 12, 2), rates: { "EUR" => BigDecimal("49.75") } }) do
      assert_equal BigDecimal("49.75"), PrivatbankRates.sale("EUR")
      assert_nil PrivatbankRates.sale("USD")
    end
  end
end
