require "test_helper"

class Admin::UsersControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in users(:admin) }

  test "покупець не бачить розділ користувачів" do
    sign_in users(:customer)
    get admin_users_path
    assert_response :not_found
  end

  test "адмін створює нового адміністратора" do
    assert_difference("User.count", 1) do
      post admin_users_path, params: { user: { name: "Новий", email: "new@example.com",
        phone: "+380501112233", password: "secret123", password_confirmation: "secret123",
        admin: false } }
    end
    assert User.find_by(email: "new@example.com").admin?
  end

  test "адмін не може змінити власну роль" do
    admin = users(:admin)
    patch admin_user_path(admin)
    assert admin.reload.admin?
  end
end
