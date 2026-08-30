module Auth
  class Login
    include Interactor

    def call
      user = User.find_by(email: context.email)
      unless user&.authenticate(context.password)
        context.fail!(errors: [ "Invalid email or password" ])
      end
      context.user = user
    end
  end
end
