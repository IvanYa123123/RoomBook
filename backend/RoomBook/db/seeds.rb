# frozen_string_literal: true

puts "== Очистка базы =="
Review.delete_all
Booking.delete_all
Room.destroy_all
Hotel.destroy_all
User.delete_all
ActiveStorage::Blob.unattached.find_each(&:purge)

SEED_IMAGES_DIR = Rails.root.join("db/seed_images")

def attach_photo(record, relative_path)
  full_path = SEED_IMAGES_DIR.join(relative_path)
  return unless File.exist?(full_path)

  record.photos.attach(
    io: File.open(full_path),
    filename: File.basename(full_path),
    content_type: "image/jpeg"
  )
end

puts "== Пользователи =="
guest = User.create!(
  email: "guest@fastbooking.ru", password: "password123", password_confirmation: "password123",
  first_name: "Иван", last_name: "Петров", phone: "+7 999 111 22 33", role: :guest
)

guest2 = User.create!(
  email: "anna@fastbooking.ru", password: "password123", password_confirmation: "password123",
  first_name: "Анна", last_name: "Смирнова", phone: "+7 999 222 33 44", role: :guest
)

host = User.create!(
  email: "host@fastbooking.ru", password: "password123", password_confirmation: "password123",
  first_name: "Сергей", last_name: "Кузнецов", phone: "+7 999 333 44 55", role: :host
)

host2 = User.create!(
  email: "host2@fastbooking.ru", password: "password123", password_confirmation: "password123",
  first_name: "Марина", last_name: "Волкова", phone: "+7 999 444 55 66", role: :host
)

reviewers = [
  ["maria@fastbooking.ru",  "Мария",   "Соколова"],
  ["alexey@fastbooking.ru", "Алексей", "Морозов"],
  ["elena@fastbooking.ru",  "Елена",   "Новикова"],
  ["dmitry@fastbooking.ru", "Дмитрий", "Фёдоров"],
  ["olga@fastbooking.ru",   "Ольга",   "Павлова"],
  ["igor@fastbooking.ru",   "Игорь",   "Семёнов"]
].map do |email, first_name, last_name|
  User.create!(
    email: email, password: "password123", password_confirmation: "password123",
    first_name: first_name, last_name: last_name, role: :guest
  )
end

DEFAULT_REVIEWS = [
  { rating: 5, body: "Потрясающий отель! Расположение идеальное, номер чистый и просторный. Завтрак превосходный." },
  { rating: 5, body: "Все супер! Сервис на уровне, вернемся снова!" },
  { rating: 4, body: "Красиво, но немного шумно. В остальном - отлично!" },
  { rating: 5, body: "Отличное соотношение цены и качества. Персонал очень вежливый, заселили раньше времени." },
  { rating: 4, body: "Хороший отель, до моря пять минут пешком. Хотелось бы побольше вариантов на завтрак." },
  { rating: 5, body: "Были с детьми — всем понравилось. Большая территория, бассейн, детская площадка." }
].freeze

HOTEL_IMAGES = (1..12).map { |i| "hotels/hotel#{i}.jpg" }.freeze
ROOM_IMAGES  = (1..6).map  { |i| "rooms/room#{i}.jpg" }.freeze

def default_description(name, city)
  "#{name} — уютное место для отдыха в городе #{city}. Комфортабельные номера, " \
  "внимательный персонал и удобное расположение рядом с главными достопримечательностями. " \
  "Для гостей работает ресторан, бесплатный Wi-Fi и круглосуточная стойка регистрации."
end

def default_gallery(seed_idx)
  [
    HOTEL_IMAGES[(seed_idx + 3) % 12],
    ROOM_IMAGES[(seed_idx + 3) % 6],
    HOTEL_IMAGES[(seed_idx + 7) % 12],
    ROOM_IMAGES[(seed_idx + 4) % 6]
  ]
end

def default_rooms(base_price, seed_idx)
  [
    {
      name: "Стандартный 2-х местный номер",
      amenities: "Wi-Fi, Кондиционер, Телевизор, Балкон",
      capacity: 2,
      price_per_night: base_price,
      description: "Уютный двухместный номер со всеми удобствами и балконом.",
      image: ROOM_IMAGES[seed_idx % 6]
    },
    {
      name: "Семейный люкс",
      amenities: "Wi-Fi, Кондиционер, Телевизор, Балкон",
      capacity: 4,
      price_per_night: ((base_price * 1.45) / 100.0).round * 100,
      description: "Просторный семейный люкс для комфортного отдыха компанией до 4 гостей.",
      image: ROOM_IMAGES[(seed_idx + 1) % 6]
    },
    {
      name: "Улучшенный номер с видом на море",
      amenities: "Wi-Fi, Кондиционер, Телевизор, Мини-бар, Вид на море",
      capacity: 2,
      price_per_night: ((base_price * 1.25) / 100.0).round * 100,
      description: "Улучшенный номер с мини-баром и живописным видом из окна.",
      image: ROOM_IMAGES[(seed_idx + 2) % 6]
    }
  ]
end

hotels_spec = [
  { name: "Шале Роза Хутор",              city: "Москва",      address: "ул. Гостиничная, 67",               base_price: 5800, image: "hotels/hotel1.jpg" },
  { name: "Marine host",                  city: "Москва",      address: "ул. Университетская, 33",           base_price: 7000, image: "hotels/hotel2.jpg" },
  { name: "HOTTEL & MARRIAGE GARDEN",     city: "Москва",      address: "ул. Садовая, 52",                   base_price: 3500, image: "hotels/hotel3.jpg" },
  { name: "Grand Hotel & Spa",            city: "Ялта",        address: "Набережная им. Ленина, 35",         base_price: 9200, image: "hotels/hotel4.jpg" },
  { name: "Вилла Елена",                  city: "Ялта",        address: "Морская ул., 3",                    base_price: 8400, image: "hotels/hotel5.jpg" },
  { name: 'Отель "Аквамарин"',            city: "Севастополь", address: "Парковая улица, 11",                base_price: 7200, image: "hotels/hotel6.jpg" },
  { name: "Апартаменты О'Мега",           city: "Севастополь", address: "ул. Пляж Омега, 4-5",               base_price: 3500, image: "hotels/hotel4.jpg" },
  {
    name: 'Парк-отель "Песочная бухта"',
    city: "Севастополь",
    address: "улица Ефремова, 38",
    base_price: 4700,
    image: "hotels/hotel12.jpg",
    description: "Курортно-оздоровительный комплекс в Севастополе, расположенный на первой береговой " \
                 "линии в многолетнем дендропарке площадью около 4 гектаров. Он находится в районе " \
                 "Стрелецкой бухты, рядом с заповедником «Херсонес Таврический» и парком имени Анны Ахматовой.",
    gallery: ["hotels/hotel9.jpg", "hotels/hotel7.jpg", "rooms/room2.jpg", "hotels/hotel11.jpg"],
    rooms: [
      {
        name: "Стандартный 2-х местный номер",
        amenities: "Wi-Fi, Кондиционер, Телевизор, Балкон",
        capacity: 2,
        price_per_night: 5800,
        description: "Светлый двухместный номер с балконом и видом на парк.",
        image: "rooms/room2.jpg"
      },
      {
        name: "Семейный люкс",
        amenities: "Wi-Fi, Кондиционер, Телевизор, Балкон",
        capacity: 4,
        price_per_night: 6300,
        description: "Двухкомнатный семейный люкс с балконом рядом с береговой линией.",
        image: "rooms/room4.jpg"
      },
      {
        name: "Стандартный 2-х местный номер (эконом)",
        amenities: "Wi-Fi, Кондиционер, Телевизор, Балкон",
        capacity: 2,
        price_per_night: 4700,
        description: "Уютный стандартный номер с балконом для двоих гостей.",
        image: "rooms/room6.jpg"
      }
    ]
  },
  { name: "Севастополь Парк",             city: "Севастополь", address: "ул. Ленина, 8",                     base_price: 5200, image: "hotels/hotel5.jpg" },
  { name: "Морской бриз",                 city: "Севастополь", address: "проспект Нахимова, 15",             base_price: 3900, image: "hotels/hotel7.jpg" },
  { name: "Херсонес Резорт",              city: "Севастополь", address: "ул. Древняя, 1",                    base_price: 8900, image: "hotels/hotel10.jpg" },
  { name: "Балаклава Лагуна",             city: "Севастополь", address: "Балаклава, наб. Назукина, 12",      base_price: 6100, image: "hotels/hotel11.jpg" },
  { name: "Вилла Фиолент",                city: "Севастополь", address: "Фиолентовское шоссе, 40",           base_price: 5600, image: "hotels/hotel8.jpg" },
  { name: "Белый берег",                  city: "Севастополь", address: "ул. Хрусталева, 27",                base_price: 4300, image: "hotels/hotel9.jpg" },
  { name: "Гранд Отель Крым",             city: "Севастополь", address: "Приморский бульвар, 2",             base_price: 9800, image: "hotels/hotel2.jpg" },
  { name: "Гостевой дом «Ласточка»",      city: "Севастополь", address: "ул. Гоголя, 19",                    base_price: 2900, image: "hotels/hotel1.jpg" },
  { name: "Классик Отель",                city: "Севастополь", address: "ул. Большая Морская, 31",           base_price: 4100, image: "hotels/hotel3.jpg" }
]

puts "== Отели, номера, фото и отзывы =="
created_hotels = []
base_time = Time.current

hotels_spec.each_with_index do |spec, idx|
  owner = idx < 9 ? host : host2
  # Ставим created_at по убыванию от первого к последнему, чтобы в GET /api/v1/hotels
  # (где сортировка created_at DESC) первые 6 популярных отелей всегда шли первыми.
  created_at = base_time - idx.minutes

  hotel = owner.hotels.create!(
    name: spec[:name],
    city: spec[:city],
    address: spec[:address],
    description: spec[:description] || default_description(spec[:name], spec[:city]),
    created_at: created_at,
    updated_at: created_at
  )

  # Главное фото + галерея
  attach_photo(hotel, spec[:image])
  gallery = spec[:gallery] || default_gallery(idx)
  gallery.each { |img_path| attach_photo(hotel, img_path) }

  # Номера
  rooms_data = spec[:rooms] || default_rooms(spec[:base_price], idx)
  created_rooms = rooms_data.map do |r|
    room = hotel.rooms.create!(
      name: r[:name],
      capacity: r[:capacity],
      price_per_night: r[:price_per_night],
      description: r[:description],
      amenities: r[:amenities]
    )
    attach_photo(room, r[:image])
    room
  end

  # Отзывы на каждый отель (через завершённые прошлые брони)
  first_room = created_rooms.first
  DEFAULT_REVIEWS.each_with_index do |rev_data, r_idx|
    reviewer = reviewers[r_idx]
    days_ago = 15 + idx * 4 + r_idx * 10
    past_booking = reviewer.bookings.new(
      room: first_room,
      check_in: Date.current - (days_ago + 3),
      check_out: Date.current - days_ago,
      guests_count: 1,
      status: :confirmed,
      total_price: 3 * first_room.price_per_night
    )
    past_booking.save!(validate: false)

    Review.create!(
      user: reviewer,
      hotel: hotel,
      booking: past_booking,
      rating: rev_data[:rating],
      body: rev_data[:body],
      created_at: Time.current - (days_ago - 1).days
    )
  end

  created_hotels << hotel
end

puts "== Демо-бронирования для guest@fastbooking.ru и anna@fastbooking.ru =="
first_hotel_room = created_hotels.first.rooms.first
second_hotel_room = created_hotels.first.rooms.second
pesoch_room = created_hotels[7].rooms.first

# 1. Предстоящая подтверждённая бронь
b1 = guest.bookings.create!(
  room: first_hotel_room, check_in: Date.current + 5, check_out: Date.current + 8, guests_count: 2
)
b1.update!(status: :confirmed)

# 2. Заявка в ожидании (можно отменить гостем или подтвердить/отклонить хостом)
guest.bookings.create!(
  room: second_hotel_room, check_in: Date.current + 14, check_out: Date.current + 16, guests_count: 3
)

# 3. Завершённая бронь БЕЗ отзыва (можно проверить форму «Оставить отзыв»)
b3 = guest.bookings.new(
  room: pesoch_room, check_in: Date.current - 12, check_out: Date.current - 9, guests_count: 2,
  status: :confirmed, total_price: 3 * pesoch_room.price_per_night
)
b3.save!(validate: false)

# 4. Завершённая бронь у второго гостя с отзывом
b4 = guest2.bookings.new(
  room: first_hotel_room, check_in: Date.current - 25, check_out: Date.current - 22, guests_count: 1,
  status: :confirmed, total_price: 3 * first_hotel_room.price_per_night
)
b4.save!(validate: false)

Review.create!(
  user: guest2, hotel: created_hotels.first, booking: b4, rating: 5,
  body: "Отличный сервис, обязательно приеду ещё раз!"
)

puts "\n== Готово =="
puts "Отелей:       #{Hotel.count}"
puts "Номеров:      #{Room.count}"
puts "Отзывов:      #{Review.count}"
puts "Бронирований: #{Booking.count}"
puts "Фото (blobs): #{ActiveStorage::Blob.count}"
puts "Гость:        guest@fastbooking.ru / password123"
puts "Гость 2:      anna@fastbooking.ru  / password123"
puts "Владелец:     host@fastbooking.ru  / password123"
puts "Владелец 2:   host2@fastbooking.ru / password123"
