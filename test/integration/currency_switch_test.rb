require "test_helper"
require "minitest/mock"

class CurrencySwitchTest < ActionDispatch::IntegrationTest
  SNAPSHOT = { date: Date.new(2026, 12, 2),
               rates: { "USD" => BigDecimal("45.45"), "PLN" => BigDecimal("12.5") } }.freeze

  test "ціни показуються в доларах після вибору USD" do
    PrivatbankRates.stub(:snapshot, SNAPSHOT) do
      patch currency_path, params: { code: "USD" }
      get products_path
      assert_includes response.body, "≈ $"
    end
  end

  test "ціни показуються в злотих після вибору PLN" do
    PrivatbankRates.stub(:snapshot, SNAPSHOT) do
      patch currency_path, params: { code: "PLN" }
      get products_path
      assert_includes response.body, "zł"
    end
  end

  test "невідома валюта ігнорується" do
    patch currency_path, params: { code: "XXX" }
    get products_path
    assert_not_includes response.body, "≈"
  end

  test "якщо курсу немає, показуються гривні" do
    PrivatbankRates.stub(:snapshot, PrivatbankRates::EMPTY) do
      patch currency_path, params: { code: "EUR" }
      get products_path
      assert_includes response.body, "₴"
    end
  end
end
