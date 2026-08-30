module Messages
  class StreamEcho
    include Interactor

    def call
      user_message = context.user_message
      content = user_message.content
      tokens = content.split(/(\s+)/)

      context.tokens = tokens
      context.full_response = content
    end
  end
end
