module Api
  module V1
    class AuthController < ApplicationController
      skip_before_action :authenticate_user!, raise: false

      def register
        result = ::Auth::Register.call(
          email: params[:email],
          password: params[:password],
          org_name: params[:org_name]
        )
        return render_errors(result.errors) if result.failure?

        issue_tokens(result.user)
      end

      def login
        result = ::Auth::Login.call(email: params[:email], password: params[:password])
        return render_errors(result.errors, status: :unauthorized) if result.failure?

        issue_tokens(result.user)
      end

      def refresh
        token = cookies.encrypted[:refresh_token]
        payload = JwtService.decode(token, purpose: :access)
        user = User.find(payload["sub"])
        issue_tokens(user)
      rescue JwtService::Error, ActiveRecord::RecordNotFound
        render_errors("Invalid refresh token", status: :unauthorized)
      end

      def logout
        clear_auth_cookies
        render_success({ message: "Logged out" })
      end

      private

      def issue_tokens(user)
        access = JwtService.encode(
          { sub: user.id, org_id: user.organization_id, role: user.role },
          purpose: :access,
          exp: 15.minutes.from_now
        )
        refresh = JwtService.encode(
          { sub: user.id, org_id: user.organization_id, role: user.role },
          purpose: :access,
          exp: 7.days.from_now
        )
        set_auth_cookies(access, refresh)
        render_success(serialize_user(user))
      end

      def serialize_user(user)
        {
          id: user.id,
          email: user.email,
          role: user.role,
          organization: {
            id: user.organization.id,
            name: user.organization.name,
            slug: user.organization.slug
          },
          entitlements: user.entitlements
        }
      end
    end
  end
end
