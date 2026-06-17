class AdminController < ApplicationController
  before_action :authorize_admin

  def index
    users = User.page(params[:page]).per(params[:per_page]|| 5)

    render json: {
      users: users.as_json(except: [ :password_digest ]),
      metaData: {
        current_page: users.current_page,
        total_pages: users.total_pages,
        total_count: users.total_count
      }
    }
  end
end
