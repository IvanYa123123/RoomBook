require "test_helper"

class ApiTest < ActionDispatch::IntegrationTest
  test "POST /api/v1/signup with snake_case" do
    assert_difference("User.count", 1) do
      post api_v1_signup_path, params: {
        email: "newguest@example.com", first_name: "Новый",
        password: "password123", password_confirmation: "password123", role: "guest"
      }
    end
    assert_response :created
    json = JSON.parse(response.body)
    assert json["token"].present?
    assert_equal "Новый", json["user"]["firstName"]
    assert_equal "guest", json["user"]["role"]
  end

  test "POST /api/v1/signup with camelCase and mismatch password" do
    assert_no_difference("User.count") do
      post api_v1_signup_path, params: {
        email: "mismatch@example.com", firstName: "Х",
        password: "password123", passwordConfirmation: "different"
      }
    end
    assert_response :unprocessable_entity
    assert JSON.parse(response.body)["errors"].any?
  end

  test "POST /api/v1/login returns token" do
    post api_v1_login_path, params: { email: users(:guest_user).email, password: "password123" }
    assert_response :success
    json = JSON.parse(response.body)
    assert json["token"].present?
    assert_equal users(:guest_user).first_name, json["user"]["firstName"]
  end

  test "GET /api/v1/hotels returns camelCase keys" do
    get api_v1_hotels_path, params: { city: "Севастополь" }
    assert_response :success
    json = JSON.parse(response.body)
    hotel = json["hotels"].first
    assert_not_nil hotel
    assert hotel.key?("imageUrl")
    assert hotel.key?("rating")
    assert hotel.key?("reviewsCount")
    assert hotel.key?("pricePerNight")
    assert_equal 1, json["meta"]["currentPage"]
  end

  test "GET /api/v1/hotels with page > total_pages resets to page 1" do
    get api_v1_hotels_path, params: { page: 999 }
    assert_response :success
    json = JSON.parse(response.body)
    assert_equal 1, json["meta"]["currentPage"]
  end

  test "GET /api/v1/hotels/:id returns detail with rooms and reviews" do
    get api_v1_hotel_path(hotels(:city_hotel))
    assert_response :success
    json = JSON.parse(response.body)
    assert json.key?("rooms")
    assert json.key?("reviews")
    assert json["rooms"].first.key?("pricePerNight")
    assert json["reviews"].first.key?("authorName")
  end

  test "POST /api/v1/bookings creates booking with camelCase" do
    user = users(:guest_user)
    headers = auth_headers(user)
    room = rooms(:suite_room)
    hotel = room.hotel

    assert_difference("Booking.count", 1) do
      post api_v1_hotel_bookings_path(hotel), 
           headers: headers,
           params: { roomId: room.id, checkIn: Date.current + 50, checkOut: Date.current + 53, guestsCount: 2 }
    end

    assert_response :created
    json = JSON.parse(response.body)
    assert_equal "pending", json["booking"]["status"]
    assert json["booking"].key?("completed")
    assert json["booking"].key?("reviewable")
    assert json["booking"]["room"].key?("photoUrl")
  end

  test "POST /api/v1/bookings without roomId returns 400" do
    user = users(:guest_user)
    headers = auth_headers(user)
    hotel = hotels(:sea_hotel)

    post api_v1_hotel_bookings_path(hotel), headers: headers, params: {}
    assert_response :bad_request
    assert_equal "Не указан номер", JSON.parse(response.body)["error"]
  end

  test "POST review with invalid booking returns 422 with errors array" do
    user = users(:guest_user)
    headers = auth_headers(user)
    hotel = hotels(:sea_hotel)

    post api_v1_hotel_reviews_path(hotel), 
         headers: headers,
         params: { rating: 5, body: "Класс" }

    assert_response :unprocessable_entity
    json = JSON.parse(response.body)
    assert json.key?("errors")
    assert json["errors"].is_a?(Array)
    assert_not json.key?("error")
  end

  test "GET missing hotel returns 404" do
    get api_v1_hotel_path(999999)
    assert_response :not_found
    assert_equal "Не найдено", JSON.parse(response.body)["error"]
  end

  test "POST booking without token returns 401" do
    hotel = hotels(:sea_hotel)
    post api_v1_hotel_bookings_path(hotel), params: { roomId: 1 }
    assert_response :unauthorized
  end

  test "PATCH /api/v1/me updates profile fields" do
    user = users(:guest_user)
    patch api_v1_me_path, headers: auth_headers(user), params: {
      firstName: "Пётр", lastName: "Иванов",
      email: "petr@example.com", phone: "+7 999 123 45 67"
    }
    assert_response :success
    json = JSON.parse(response.body)
    assert_equal "Пётр", json["user"]["firstName"]
    assert_equal "Иванов", json["user"]["lastName"]
    assert_equal "petr@example.com", json["user"]["email"]
    assert_equal "+7 999 123 45 67", json["user"]["phone"]
  end

  test "PATCH /api/v1/me clears phone with empty string or null" do
    user = users(:guest_user)
    user.update!(phone: "+7 999 111 22 33")
    headers = auth_headers(user)

    patch api_v1_me_path, headers: headers, params: { phone: "" }
    assert_response :success
    assert_nil JSON.parse(response.body)["user"]["phone"]
    assert_nil user.reload.phone

    user.update!(phone: "+7 999 111 22 33")
    patch api_v1_me_path, headers: headers, params: { phone: nil }, as: :json
    assert_response :success
    assert_nil user.reload.phone
  end

  test "PATCH /api/v1/me rejects invalid phone" do
    user = users(:guest_user)
    patch api_v1_me_path, headers: auth_headers(user), params: { phone: "12345" }
    assert_response :unprocessable_entity
    json = JSON.parse(response.body)
    assert_kind_of Array, json["errors"]
    assert json["errors"].any? { |e| e.include?("+7 999 999 99 99") }
  end

  test "PATCH /api/v1/me rejects taken email" do
    user = users(:guest_user)
    patch api_v1_me_path, headers: auth_headers(user),
          params: { email: users(:host_user).email }
    assert_response :unprocessable_entity
    assert JSON.parse(response.body)["errors"].any?
    assert_equal "guest@example.com", user.reload.email
  end

  test "PATCH /api/v1/me without token returns 401" do
    patch api_v1_me_path, params: { firstName: "Хакер" }
    assert_response :unauthorized
    assert_equal "Требуется вход", JSON.parse(response.body)["error"]
  end

  test "PATCH /api/v1/me clears last name with empty string" do
    user = users(:guest_user)
    patch api_v1_me_path, headers: auth_headers(user), params: { lastName: "" }
    assert_response :success
    assert_nil user.reload.last_name
    assert_equal "Иван", JSON.parse(response.body)["user"]["fullName"]
  end

  test "PATCH /api/v1/me ignores role and api_token" do
    user = users(:guest_user)
    headers = auth_headers(user)
    token = user.api_token

    patch api_v1_me_path, headers: headers,
          params: { role: "host", api_token: "hacked", firstName: user.first_name }
    assert_response :success
    user.reload
    assert_equal "guest", user.role
    assert_equal token, user.api_token
  end
end
