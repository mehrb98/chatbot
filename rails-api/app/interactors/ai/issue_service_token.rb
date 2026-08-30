module AI
  class IssueServiceToken
    include Interactor

    def call
      user = context.user
      token = JwtService.encode(
        {
          sub: user.id,
          org_id: user.organization_id,
          turn_id: context.turn_id
        },
        purpose: :service,
        exp: 5.minutes.from_now
      )
      context.service_token = token
    end
  end
end
