module Auth
  class Register
    include Interactor

    def call
      ActiveRecord::Base.transaction do
        org = Organization.create!(name: context.org_name || "My Organization")
        Subscription.create!(organization: org, plan: "free", entitlements: %w[chat product_search create_order])
        user = User.create!(
          organization: org,
          email: context.email,
          password: context.password,
          role: :owner
        )
        context.user = user
      end
    rescue ActiveRecord::RecordInvalid => e
      context.fail!(errors: e.record.errors.full_messages)
    end
  end
end
