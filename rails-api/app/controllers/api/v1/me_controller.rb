module Api
  module V1
    class MeController < ApplicationController
      before_action :authenticate_user!

      def show
        render_success({
          id: current_user.id,
          email: current_user.email,
          role: current_user.role,
          organization: {
            id: current_user.organization.id,
            name: current_user.organization.name,
            slug: current_user.organization.slug
          },
          
          entitlements: current_user.entitlements
        })
      end
    end
  end
end
