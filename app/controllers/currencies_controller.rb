class CurrenciesController < ApplicationController
  def update
    code = params[:code].to_s.upcase
    session[:currency] = code if ApplicationHelper::CURRENCIES.include?(code)
    redirect_back fallback_location: root_path, status: :see_other
  end
end
