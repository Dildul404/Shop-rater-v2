# ERD shop_rater_v2

Tanda "baru" pada kolom = ditambahkan lewat migrasi. Tabel `SHOP_PRODUCTS`, `SHOP_REVIEW_REPLIES`, `SHOP_FAVORITES`, `SHOP_REVIEW_REPORTS` adalah tabel baru.

```mermaid
erDiagram
  USERS |o--o{ SHOPS : memiliki
  CATEGORIES ||--o{ SHOPS : mengelompokkan
  LOCATIONS ||--o{ SHOPS : lokasi
  LOCATIONS |o--o{ LOCATIONS : induk
  SHOPS ||--o| SHOP_ADDRESSES : alamat
  SHOPS ||--o| SHOP_CONTACTS : kontak
  SHOPS ||--o| SHOP_SOCIAL_MEDIA : sosmed
  SHOPS ||--o{ SHOP_IMAGES : foto
  SHOPS ||--o{ SHOP_OPERATING_HOURS : jam_buka
  SHOPS ||--o{ SHOP_PRODUCTS : menjual
  SHOPS ||--o{ SHOP_REVIEWS : diulas
  USERS ||--o{ SHOP_REVIEWS : menulis
  SHOP_REVIEWS ||--o| SHOP_REVIEW_REPLIES : dibalas
  USERS ||--o{ SHOP_REVIEW_REPLIES : membalas
  SHOPS ||--o{ SHOP_FAVORITES : difavoritkan
  USERS ||--o{ SHOP_FAVORITES : menyimpan
  SHOP_REVIEWS ||--o{ SHOP_REVIEW_REPORTS : dilaporkan
  USERS ||--o{ SHOP_REVIEW_REPORTS : melapor

  USERS {
    bigint id PK
    varchar name
    varchar email UK
    varchar password_hash
    enum role "admin, owner, customer"
    varchar avatar_url "baru"
    enum status "baru"
    timestamp created_at
    timestamp updated_at
  }
  CATEGORIES {
    bigint id PK
    varchar name
    varchar slug UK
    varchar icon
    timestamp created_at
    timestamp updated_at
  }
  LOCATIONS {
    bigint id PK
    varchar name
    enum type
    bigint parent_id FK
    timestamp created_at
  }
  SHOPS {
    bigint id PK
    bigint owner_id FK
    bigint category_id FK
    bigint location_id FK
    varchar name
    varchar slug UK
    text description
    decimal latitude
    decimal longitude
    enum status
    decimal avg_rating "baru"
    int review_count "baru"
    timestamp created_at
    timestamp updated_at
  }
  SHOP_ADDRESSES {
    bigint shop_id PK, FK
    varchar street
    varchar postal_code
    varchar country
  }
  SHOP_CONTACTS {
    bigint shop_id PK, FK
    varchar phone
    varchar email
    varchar whatsapp
    varchar website
  }
  SHOP_SOCIAL_MEDIA {
    bigint shop_id PK, FK
    varchar instagram
    varchar facebook
    varchar tiktok
  }
  SHOP_IMAGES {
    bigint id PK
    bigint shop_id FK
    varchar url
    varchar alt
    boolean is_primary
    timestamp created_at
  }
  SHOP_OPERATING_HOURS {
    bigint id PK
    bigint shop_id FK
    tinyint day_of_week
    time open_time
    time close_time
    boolean is_closed
    timestamp created_at
  }
  SHOP_REVIEWS {
    bigint id PK
    bigint shop_id FK
    bigint user_id FK
    tinyint rating
    text comment
    enum status "baru"
    timestamp created_at
    timestamp updated_at
  }
  SHOP_PRODUCTS {
    bigint id PK
    bigint shop_id FK
    varchar name
    text description
    decimal price
    varchar image_url
    boolean is_active
    timestamp created_at
    timestamp updated_at
  }
  SHOP_REVIEW_REPLIES {
    bigint id PK
    bigint review_id FK
    bigint owner_id FK
    text content
    timestamp created_at
    timestamp updated_at
  }
  SHOP_FAVORITES {
    bigint user_id PK, FK
    bigint shop_id PK, FK
    timestamp created_at
  }
  SHOP_REVIEW_REPORTS {
    bigint id PK
    bigint review_id FK
    bigint reporter_id FK
    bigint handled_by FK
    varchar reason
    text description
    enum status
    timestamp handled_at
    timestamp created_at
  }
```
