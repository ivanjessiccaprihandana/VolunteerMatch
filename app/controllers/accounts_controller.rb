# Lets a user permanently delete their own account and personal data.
class AccountsController < ApplicationController
  before_action :require_login

  def edit
  end

  def destroy
    unless current_user.authenticate(params[:password].to_s)
      flash.now[:alert] = "Wrong password. Your account was not deleted."
      return render :edit, status: :unprocessable_entity
    end

    unless current_user.deletable?
      flash.now[:alert] = current_user.organization? ?
        "First cancel your upcoming events that still have active volunteers." :
        "First cancel your sign-ups for upcoming events."
      return render :edit, status: :unprocessable_entity
    end

    current_user.destroy!
    reset_session
    redirect_to root_path, notice: "Your account and data have been deleted."
  end
end
