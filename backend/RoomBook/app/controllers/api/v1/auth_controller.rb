module Api
  module V1
    class AuthController < BaseController
      def signup
        user = User.new(
          email: params[:email],
          password: params[:password],
          password_confirmation: param_any(:password_confirmation, :passwordConfirmation) || params[:password],
          first_name: param_any(:first_name, :firstName),
          last_name: param_any(:last_name, :lastName),
          phone: param_any(:phone),
          role: param_any(:role).presence_in(%w[guest host]) || "guest"
        )

        if user.save
          render json: { token: user.api_token, user: UserSerializer.call(user) }, status: :created
        else
          render_errors(user)
        end
      rescue ActiveRecord::RecordNotUnique
        # Гонка между valid? и INSERT: уникальный индекс по email.
        render json: { errors: ["E-mail уже занят"] }, status: :unprocessable_entity
      end

      def login
        user = User.find_by(email: params[:email].to_s.strip.downcase)

        if user&.authenticate(params[:password].to_s)
          user.ensure_api_token!
          render json: { token: user.api_token, user: UserSerializer.call(user) }
        else
          render json: { error: "Неверный e-mail или пароль" }, status: :unauthorized
        end
      end

      def me
        return render(json: { error: "Требуется вход" }, status: :unauthorized) unless current_user
        render json: { user: UserSerializer.call(current_user) }
      end

      def update_me
        return render(json: { error: "Требуется вход" }, status: :unauthorized) unless current_user

        attrs = {}
        {
          first_name: %i[first_name firstName],
          last_name: %i[last_name lastName],
          email: %i[email],
          phone: %i[phone]
        }.each do |attr, keys|
          next unless keys.any? { |key| params.key?(key) }

          value = param_any(*keys)
          attrs[attr] = value.is_a?(String) ? value.presence : value
        end

        if current_user.update(attrs)
          render json: { user: UserSerializer.call(current_user) }
        else
          render_errors(current_user)
        end
      rescue ActiveRecord::RecordNotUnique
        render json: { errors: ["E-mail уже занят"] }, status: :unprocessable_entity
      end

      def logout
        current_user&.update_column(:api_token, SecureRandom.hex(32))
        head :no_content
      end
    end
  end
end
