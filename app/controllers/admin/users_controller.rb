module Admin
  class UsersController < BaseController
    def index
      @users = User.order(:created_at)
    end

    def new
      @user = User.new
    end

    def create
      @user = User.new(user_params)
      @user.admin = true # роль задається лише тут, на сервері, а не з форми
      if @user.save
        redirect_to admin_users_path, notice: "Адміністратора #{@user.email} створено."
      else
        render :new, status: :unprocessable_entity
      end
    end

    # перемикає роль: покупець <-> адміністратор
    def update
      user = User.find(params[:id])
      if user == current_user
        redirect_to admin_users_path, alert: "Не можна змінити власну роль."
      elsif user.admin? && User.where(admin: true).count <= 1
        redirect_to admin_users_path, alert: "Має лишитися хоча б один адміністратор."
      else
        user.update!(admin: !user.admin?)
        redirect_to admin_users_path, notice: "Роль користувача #{user.email} змінено."
      end
    end

    private

    def user_params
      params.require(:user).permit(:name, :email, :phone, :password, :password_confirmation)
    end
  end
end
