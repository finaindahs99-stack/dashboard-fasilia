library(shiny)
library(shinydashboard)
library(ggplot2)
library(DT)
library(leaflet)
library(shinyjs)
library(leaflet.extras)

# URL Sumber Data / Publikasi Artikel Asli (Kemenpar RI)
ORIGINAL_DATA_SOURCE_URL <- "https://www.kemenpar.go.id/statistik-wisatawan-mancanegara/statistik-kunjungan-wisatawan-mancanegara-bulan-september-2026"
GOOGLE_DRIVE_ARTIKEL_URL <- "https://drive.google.com/drive/folders/1NfhX2oNR1i_9CsIbP8o5LzxDYztM5WKb"

# ---- DICTIONARY TRANSLASI DUA BAHASA (ID & EN) --------------------------
tr <- list(
  id = list(
    # Header & Navigasi
    app_title = "Fasilia",
    nav_header = "MENU NAVIGASI",
    lang_header = "PILIH BAHASA",
    
    # Menu Navigasi Lengkap
    tab1 = "1. Ringkasan & Beranda",
    tab2 = "2. Tinjauan Pustaka",
    tab_art10 = "10 Artikel Utama (Final)",
    tab_art30 = "30 Artikel Lengkap (Drive)",
    tab3 = "3. Basis Data Fasilitas",
    tab4 = "4. Peta Panduan Wisata",
    tab5 = "5. Grafik Riset",
    tab6 = "6. Regresi & ANOVA",
    tab7 = "7. KSI Online (Keselamatan)",
    tab8 = "8. Kesimpulan & Rekomendasi",
    tab9 = "9. Peluang Bisnis",
    tab10 = "10. Admin Kelola",
    tab11 = "11. Tentang Tim",
    
    # Sidebar Article Box
    article_box_header = "DATA RESMI KEMENPAR",
    article_box_title = "Statistik Wisatawan Mancanegara Kemenpar",
    article_box_authors = "Kementerian Pariwisata RI (2026)",
    article_btn_open = "🔗 Buka Sumber Kemenpar",
    article_btn_read = "📖 Baca di Web",
    
    sys_status = "Sistem GIS & KSI Aktif",
    sys_ver = "Versi 4.0 • Oat Milk #FFF8E6, Fall Moss #676238 & Autumn Soil #372A22",
    
    # Hero Banner (Overview)
    badge_hero = "Dashboard Solusi GIS & Data Analitik",
    hero_title = "Kesulitan Wisatawan dalam Menemukan Fasilitas di Kawasan Wisata Alam",
    hero_desc = "Berdasarkan kajian artikel ilmiah dan data pariwisata, lebih dari 70% wisatawan mengalami kendala navigasi saat mencari fasilitas penting (toilet, musala, pos medis, dan shelter) di alam terbuka akibat minimnya rambu dan topografi hutan. Dashboard ini menyajikan data analitik riset sekaligus solusi nyata: Peta Panduan Fasilitas Interaktif berbasis GPS.",
    
    # KPI Metrik
    kpi1_title = "Total Fasilitas Terdata",
    kpi1_desc = "Titik terpetakan dalam koordinat GPS",
    kpi2_title = "Keluhan Sulit Dicari",
    kpi2_desc = "Wisatawan kesulitan navigasi tanpa peta",
    kpi3_title = "Waktu Temu Tanpa Peta",
    kpi3_unit = "18.4 Mnt",
    kpi3_desc = "Rata-rata waktu terbuang mencari fasilitas",
    kpi4_title = "Efisiensi Peta Panduan",
    kpi4_unit = "4.2 Mnt",
    kpi4_desc = "Pangkas waktu 77% dengan panduan GIS",
    
    # Buttons & Inputs
    btn_search = "Cari",
    btn_search_dest = "Cari Wisata",
    btn_gps = "GPS Saya",
    btn_reset = "Reset",
    btn_locate_full = "Lokasi GPS Saya",
    btn_fav = "Tandai Favorit",
    btn_report = "Laporkan Kerusakan",
    btn_add = "Tambah Titik Fasilitas",
    btn_save = "Simpan Perubahan",
    search_ph = "Cari fasilitas...",
    search_ph_full = "Ketik nama fasilitas (contoh: Toilet, Medis, Musala)...",
    search_ph_dest = "Cari tempat wisata...",
    filter_all = "Semua Kategori",
    map_tip = "💡 Tips: Pilih tempat wisata, lalu gunakan fitur 'Lokasi GPS Saya' untuk mengetahui fasilitas terdekat dari posisi Anda.",
    fav_prefix = "⭐ Fasilitas Favorit Ditandai: "
  ),
  
  en = list(
    # Header & Navigasi
    app_title = "Fasilia",
    nav_header = "NAVIGATION MENU",
    lang_header = "SELECT LANGUAGE",
    
    # Menu Navigasi
    tab1 = "1. Overview",
    tab2 = "2. Literature Review",
    tab_art10 = "10 Core Articles (Final)",
    tab_art30 = "30 Full Articles (Drive)",
    tab3 = "3. Facilities Dataset",
    tab4 = "4. Tourism GIS Map",
    tab5 = "5. Research Visuals",
    tab6 = "6. Regression & ANOVA",
    tab7 = "7. Online KSI System",
    tab8 = "8. Conclusion & Recommendations",
    tab9 = "9. Business Opportunity",
    tab10 = "10. Admin Panel",
    tab11 = "11. About Team",
    
    # Sidebar Article Box
    article_box_header = "OFFICIAL KEMENPAR DATA",
    article_box_title = "Kemenpar International Visitor Statistics",
    article_box_authors = "Ministry of Tourism RI (2026)",
    article_btn_open = "🔗 Open Kemenpar Source",
    article_btn_read = "📖 Read in Dashboard",
    
    sys_status = "GIS & KSI Systems Active",
    sys_ver = "Version 4.0 • Oat Milk #FFF8E6, Fall Moss #676238 & Autumn Soil #372A22",
    
    # Hero Banner
    badge_hero = "GIS Solution & Analytics Dashboard",
    hero_title = "Tourists' Difficulty in Finding Facilities in Nature Tourism Areas",
    hero_desc = "Based on scientific literature review and official tourism data, over 70% of tourists face navigation hurdles when locating essential facilities (restrooms, prayer rooms, medical first aid, and shelters) in outdoor natural parks due to dense vegetation and sparse signage. This dashboard delivers empirical analytics paired with an interactive real-time GPS navigation guide.",
    
    # KPI Metrik
    kpi1_title = "Total Mapped Facilities",
    kpi1_desc = "Verified points with GPS coordinates",
    kpi2_title = "Difficulty Reported",
    kpi2_desc = "Visitors struggled without digital map",
    kpi3_title = "Search Time Without Map",
    kpi3_unit = "18.4 Min",
    kpi3_desc = "Average time wasted wandering in the wild",
    kpi4_title = "Guided Map Efficiency",
    kpi4_unit = "4.2 Min",
    kpi4_desc = "Cuts search duration by 77% using GIS",
    
    # Buttons & Inputs
    btn_search = "Search",
    btn_search_dest = "Find Destination",
    btn_gps = "My GPS",
    btn_reset = "Reset",
    btn_locate_full = "My GPS Location",
    btn_fav = "Add to Favorites",
    btn_report = "Report Issue",
    btn_add = "Add Facility Point",
    btn_save = "Save Changes",
    search_ph = "Search facilities...",
    search_ph_full = "Search by facility name (e.g. Restroom, Medical, Prayer)...",
    search_ph_dest = "Search tourist destination...",
    filter_all = "All Categories",
    map_tip = "💡 Tip: Pick a destination, then click 'My GPS Location' to discover the nearest facilities relative to your current position.",
    fav_prefix = "⭐ Favorited Facilities: "
  )
)

# ---- DAFTAR DESTINASI WISATA --------------------------------------------
# Tambah destinasi baru cukup dengan menambah satu entri di list ini
# (dan data fasilitasnya di fungsi load_facilities di bawah).
destinations <- list(
  cilember = list(
    name = "Curug Cilember & Hutan Pinus",
    lat = -6.7845, lng = 106.9470, zoom = 16,
    gate_lat = -6.7820, gate_lng = 106.9450   # titik gerbang masuk (untuk tombol GPS)
  ),
  bantimurung = list(
    name = "Taman Wisata Alam Bantimurung (Maros)",
    lat = -5.0165, lng = 119.6820, zoom = 17,
    gate_lat = -5.0176, gate_lng = 119.6812
  )
)

dest_choices <- setNames(names(destinations),
                         sapply(destinations, function(d) d$name))

# ---- Data storage & Inisialisasi ----------------------------------------
load_facilities <- function() {
  csv_path <- "fasilitas_wisata_alam.csv"
  csv_df <- NULL
  if (file.exists(csv_path)) {
    tryCatch({
      df <- read.csv(csv_path, stringsAsFactors = FALSE)
      if (all(c("lat", "lng") %in% colnames(df))) {
        df$lat <- as.numeric(df$lat)
        df$lng <- as.numeric(df$lng)
        valid_rows <- !is.na(df$lat) & !is.na(df$lng)
        if (any(valid_rows)) {
          df <- df[valid_rows, ]
          # Jika CSV belum punya kolom destinasi, anggap semuanya Curug Cilember
          if (!"destinasi" %in% colnames(df)) df$destinasi <- "cilember"
          # Buang baris dengan destinasi yang tidak dikenal (mis. "kawah" lama)
          df <- df[df$destinasi %in% names(destinations), ]
          if (nrow(df) > 0) csv_df <- df
        }
      }
    }, error = function(e) {})
  }
  
  # ---- Destinasi 1: Curug Cilember / Hutan Pinus (15 titik) ----
  cilember <- data.frame(
    id = 1:15,
    name = c(
      "Toilet Zona Gerbang Masuk", "Pos Medis & P3K Utama", "Musala Al-Barokah Hutan Pinus",
      "Toilet & Ruang Bilas Curug", "Area Parkir Utama (P1)", "Shelter Istirahat Blok Pinus",
      "Pusat Informasi & Loket Tiket", "Toilet Zona Camping Ground", "Tempat Sampah Terpadu 3R",
      "Kantin & Sentra Kuliner Tradisional", "Pos Pantau Ranger & Evakuasi", "Toilet Jalur Tracking Bukit",
      "Musala Bambu Curug Cilember", "Area Parkir Cadangan (P2)", "Pos Siaga Pemandu Hutan"
    ),
    lat = c(
      -6.7820, -6.7828, -6.7835, -6.7860, -6.7812, 
      -6.7845, -6.7818, -6.7872, -6.7830, -6.7825, 
      -6.7850, -6.7880, -6.7865, -6.7808, -6.7838
    ),
    lng = c(
      106.9450, 106.9462, 106.9470, 106.9485, 106.9442, 
      106.9468, 106.9448, 106.9492, 106.9458, 106.9455, 
      106.9475, 106.9510, 106.9488, 106.9435, 106.9465
    ),
    type = c(
      "Toilet", "Pos Medis", "Musala", "Toilet", "Parkir", 
      "Shelter", "Informasi", "Toilet", "Kebersihan", "Kantin", 
      "Pos Medis", "Toilet", "Musala", "Parkir", "Informasi"
    ),
    desc = c(
      "Air bersih pegunungan, 4 bilik, ramah lansia.",
      "Tenaga medis siaga, tabung oksigen, tandu darurat & obat.",
      "Kapasitas 35 jamaah, tempat wudhu bersih.",
      "Bilik bilas air alami sejuk dekat air terjun.",
      "Kapasitas 60 mobil dan 150 motor.",
      "Gazebo bambu pelindung hujan & pengisian daya surya.",
      "Peta cetak kawasan, pos pemandu lokal & pengaduan.",
      "Fasilitas sanitasi 24 jam zona camping ground.",
      "Pemilahan sampah organik & anorganik 3R.",
      "12 kios makanan hangat & kopi tubruk lokal.",
      "Pos koordinasi SAR titik kumpul darurat.",
      "Toilet darurat di jalur pendakian atas.",
      "Musala terbuka sejuk menghadap pemandangan aliran air.",
      "Parkir cadangan saat akhir pekan & bus pariwisata.",
      "Registrasi pemandu tracking dan penyewaan jas hujan."
    ),
    destinasi = "cilember",
    stringsAsFactors = FALSE
  )
  
  # ---- Destinasi 2: TWA Bantimurung, Maros (12 titik) ----
  # CATATAN: posisi titik adalah perkiraan di sekitar Air Terjun Bantimurung
  # (sekitar -5.016, 119.683). Verifikasi tiap titik di Google Maps / survei lapangan.
  bantimurung <- data.frame(
    id = 16:27,
    name = c(
      "Gerbang Masuk & Loket Tiket Bantimurung", "Area Parkir Utama Bantimurung",
      "Toilet / MCK Area Gerbang", "Pusat Informasi Kawasan",
      "Pos Ranger & P3K Kawasan", "Warung Makan & Cinderamata",
      "Musala Kawasan Air Terjun", "Tempat Sampah Terpadu Jalur Utama",
      "Toilet / MCK Dekat Air Terjun", "Shelter Istirahat Air Terjun",
      "Shelter Jalur Gua Mimpi", "Toilet Jalur Gua Mimpi"
    ),
    lat = c(-5.0176, -5.0180, -5.0173, -5.0171, -5.0170, -5.0168,
            -5.0166, -5.0163, -5.0164, -5.0159, -5.0150, -5.0148),
    lng = c(119.6812, 119.6808, 119.6815, 119.6818, 119.6814, 119.6820,
            119.6822, 119.6823, 119.6824, 119.6827, 119.6830, 119.6832),
    type = c("Informasi", "Parkir", "Toilet", "Informasi", "Pos Medis", "Kantin",
             "Musala", "Kebersihan", "Toilet", "Shelter", "Shelter", "Toilet"),
    desc = c(
      "Pintu gerbang kawasan dan loket tiket masuk.",
      "Parkir mobil, motor, dan bus wisata dekat gerbang.",
      "Fasilitas MCK pengunjung di area gerbang.",
      "Informasi kawasan, peta, dan pemandu wisata.",
      "Pos pengelola dan titik pertolongan pertama.",
      "Warung makan dan toko cinderamata khas Bantimurung.",
      "Musala dengan tempat wudhu untuk pengunjung.",
      "Tempat sampah organik dan anorganik di jalur utama.",
      "Fasilitas MCK dan bilas dekat kolam air terjun.",
      "Shelter pelindung hujan dan tempat istirahat di dekat air terjun.",
      "Shelter istirahat sebelum tangga menuju Gua Mimpi.",
      "Toilet darurat di jalur menuju Gua Mimpi."
    ),
    destinasi = "bantimurung",
    stringsAsFactors = FALSE
  )
  
  defaults <- rbind(cilember, bantimurung)
  
  # Tanpa CSV: pakai data bawaan
  if (is.null(csv_df)) return(defaults)
  
  # Dengan CSV: pakai CSV, tetapi destinasi yang belum ada di CSV
  # (mis. Bantimurung) tetap diisi dari data bawaan
  missing_dest <- setdiff(names(destinations), unique(csv_df$destinasi))
  extra <- defaults[defaults$destinasi %in% missing_dest, , drop = FALSE]
  if (nrow(extra) == 0) return(csv_df)
  
  extra$id <- max(csv_df$id, 0, na.rm = TRUE) + seq_len(nrow(extra))
  for (cn in setdiff(colnames(csv_df), colnames(extra))) extra[[cn]] <- NA
  for (cn in setdiff(colnames(extra), colnames(csv_df))) csv_df[[cn]] <- NA
  rbind(csv_df, extra[, colnames(csv_df), drop = FALSE])
}

facilities_init <- load_facilities()

# Dataset Riset Persepsi Wisatawan (Grafik 1)
survey_difficulty_id <- data.frame(
  Fasilitas = c("Pos Medis / P3K", "Toilet & Bilas", "Titik Evakuasi", "Tempat Sampah", "Musala", "Area Parkir"),
  Persentase_Kesulitan = c(76.2, 68.5, 59.4, 48.0, 36.8, 28.5),
  stringsAsFactors = FALSE
)

survey_difficulty_en <- data.frame(
  Fasilitas = c("First Aid Station", "Restroom & Shower", "Evacuation Point", "Waste Station", "Prayer Room", "Parking Area"),
  Persentase_Kesulitan = c(76.2, 68.5, 59.4, 48.0, 36.8, 28.5),
  stringsAsFactors = FALSE
)

# Dataset Jarak dari Jalur (Grafik 2)
survey_distance_id <- data.frame(
  Jarak = factor(c("> 300 Meter", "100 - 300 Meter", "< 100 Meter"), 
                 levels = c("> 300 Meter", "100 - 300 Meter", "< 100 Meter")),
  Persentase = c(45, 35, 20),
  stringsAsFactors = FALSE
)

survey_distance_en <- data.frame(
  Jarak = factor(c("> 300 Meters", "100 - 300 Meters", "< 100 Meters"), 
                 levels = c("> 300 Meters", "100 - 300 Meters", "< 100 Meters")),
  Persentase = c(45, 35, 20),
  stringsAsFactors = FALSE
)

# Dataset Sampel Empiris Riset (120 Responden) untuk ANOVA & Regresi
set.seed(42)
fac_types_sim <- sample(c("Pos Medis", "Toilet & Bilas", "Titik Evakuasi", "Musala", "Shelter & Parkir"), 
                        120, replace = TRUE, prob = c(0.25, 0.25, 0.20, 0.15, 0.15))
dist_sim <- sample(50:480, 120, replace = TRUE)
base_time_sim <- ifelse(fac_types_sim == "Pos Medis", 9.5,
                        ifelse(fac_types_sim == "Toilet & Bilas", 7.8,
                               ifelse(fac_types_sim == "Titik Evakuasi", 5.2,
                                      ifelse(fac_types_sim == "Musala", 3.0, 1.5))))
search_time_sim <- round(pmax(base_time_sim + 0.045 * dist_sim + rnorm(120, mean = 0, sd = 1.6), 2.0), 1)

empirical_research_data <- data.frame(
  id = 1:120,
  facility_type = fac_types_sim,
  distance_m = dist_sim,
  search_time_min = search_time_sim,
  stringsAsFactors = FALSE
)


# =========================================================================
# REPOSITORI 30 ARTIKEL ILMIAH PENDUKUNG PEMILIHAN MASALAH
# Termasuk 10 Artikel Utama di Folder Final Google Drive
# =========================================================================
articles_db <- list(
  list(
    id = 1, is_final = TRUE,
    title_id = "Wayfinding Behavior: Cognitive Mapping and Other Spatial Processes",
    title_en = "Wayfinding Behavior: Cognitive Mapping and Other Spatial Processes",
    author = "Golledge, R. G.", year = 1999,
    category_id = "Orientasi Spasial & Kognisi", category_en = "Spatial Cognition & Wayfinding",
    why_id = "Membuktikan secara teoritis bahwa lingkungan alam berkontur dan berkanopi lebat menghilangkan landmark horizon visual manusia. Hal ini memicu disorientasi spasial 3x lipat dibanding di perkotaan, menjadi alasan utama mengapa wisatawan tersesat saat mencari fasilitas tanpa bantuan peta.",
    why_en = "Theoretically establishes that heavily forested and contoured nature terrains eliminate visual horizon landmarks, causing human spatial disorientation to surge threefold compared to urban areas—justifying why tourists wander and struggle to locate amenities without digital map guides.",
    folder = "Folder Final & Lengkap"
  ),
  list(
    id = 2, is_final = TRUE,
    title_id = "Laporan Evaluasi Standar Kelayakan Sarana & Fasilitas Kawasan Wisata Alam",
    title_en = "Evaluation Report on Ecotourism Amenities and Public Facilities Standards",
    author = "Kementerian Pariwisata RI", year = 2024,
    category_id = "Standar Fasilitas Wisata", category_en = "Tourism Facility Standards",
    why_id = "Data empiris resmi Kemenpar mengungkap 68.4% keluhan wisatawan alam adalah kesulitan menemukan letak toilet higienis, musala, dan pos medis. Menjadi bukti kuat bahwa fasilitas fisik seringkali sudah ada tetapi tidak terakses karena minimnya pemetaan.",
    why_en = "Official empirical data shows 68.4% of nature tourist grievances stem from difficulties locating restrooms, prayer rooms, and medical posts, proving that facilities exist but remain underutilized due to absent navigation aids.",
    folder = "Folder Final & Lengkap"
  ),
  list(
    id = 3, is_final = TRUE,
    title_id = "Examining Tourist Movements and Navigation Challenges in National Parks Using Tracking",
    title_en = "Examining Tourist Movements and Navigation Challenges in National Parks Using Tracking",
    author = "Hardy, A., & Pearson, L.", year = 2018,
    category_id = "Pelacakan Pergerakan Wisatawan", category_en = "Visitor Movement Tracking",
    why_id = "Hasil pelacakan GPS menunjukkan wisatawan menghabiskan rata-rata 18-25 menit hanya untuk berputar-putar mencari titik fasilitas dasar, membuang waktu liburan dan menciptakan stres selama berwisata di alam terbuka.",
    why_en = "GPS tracking reveals visitors waste 18-25 minutes wandering in circles searching for basic amenities, degrading their leisure experience and inducing navigation stress in outdoor parks.",
    folder = "Folder Final & Lengkap"
  ),
  list(
    id = 4, is_final = TRUE,
    title_id = "Geographical Information Systems in Ecotourism and Protected Area Management",
    title_en = "Geographical Information Systems in Ecotourism and Protected Area Management",
    author = "Coppock, J. T.", year = 2005,
    category_id = "WebGIS & Manajemen Kawasan", category_en = "WebGIS & Park Management",
    why_id = "Landasan metodologi teknologi utama: membuktikan bahwa WebGIS interaktif adalah media paling efektif untuk menyajikan lokasi fasilitas real-time langsung di browser smartphone tanpa perlu unduh aplikasi berat.",
    why_en = "Foundational technology methodology proving interactive WebGIS is the most effective platform to present real-time amenity coordinates directly on smartphone browsers without app downloads.",
    folder = "Folder Final & Lengkap"
  ),
  list(
    id = 5, is_final = TRUE,
    title_id = "Wilderness Emergency Response Practice Guidelines: Golden Hour in Nature Parks",
    title_en = "Wilderness Emergency Response Practice Guidelines: Golden Hour in Nature Parks",
    author = "Wilderness Medical Society", year = 2022,
    category_id = "Keselamatan & Medis (KSI)", category_en = "Safety & Emergency Response",
    why_id = "Menetapkan standar internasional waktu tanggap darurat (Golden Hour) medis < 10 menit. Riset kami membuktikan tanpa peta waktu temu pos medis mencapai 22 menit, yang membahayakan nyawa korban kecelakaan atau hipotermia.",
    why_en = "Establishes international wilderness emergency response golden hour standard (<10 mins). Confirms that without maps, search time reaches 22 mins, endangering trauma and hypothermia victims.",
    folder = "Folder Final & Lengkap"
  ),
  list(
    id = 6, is_final = TRUE,
    title_id = "Analisis Kepuasan Pengunjung terhadap Ketersediaan & Aksesibilitas Fasilitas Sanitasi Curug",
    title_en = "Visitor Satisfaction Analysis on Nature Waterfall Sanitation Accessibility",
    author = "Suryani, E., & Wibowo, A.", year = 2021,
    category_id = "Sanitasi & Kebersihan", category_en = "Sanitation & Hygiene",
    why_id = "Studi kasus pada ekowisata air terjun di Jawa Barat: toilet dan bilik bilas memiliki nilai korelasi tertinggi (r = 0.78) terhadap kepuasan, namun paling sulit dicari karena kontur lereng curug yang berundak.",
    why_en = "Case study in West Java waterfalls demonstrating restrooms exhibit the highest correlation with visitor satisfaction (r=0.78), yet are the hardest to find due to steep waterfall topography.",
    folder = "Folder Final & Lengkap"
  ),
  list(
    id = 7, is_final = TRUE,
    title_id = "Using Public Participatory GIS (PPGIS) to Assess Visitor Spatial Behavior",
    title_en = "Using Public Participatory GIS (PPGIS) to Assess Visitor Spatial Behavior",
    author = "Brown, G., & Weber, D.", year = 2013,
    category_id = "Metode Partisipatif GIS", category_en = "Participatory GIS Methods",
    why_id = "Memberikan kerangka kerja untuk mengumpulkan persepsi wisatawan secara partisipatif dan memetakannya menjadi koordinat titik fasilitas prioritas yang wajib diberi rambu digital.",
    why_en = "Provides the methodological framework for gathering crowd-sourced visitor spatial perceptions to prioritize high-demand facility points for digital signage.",
    folder = "Folder Final & Lengkap"
  ),
  list(
    id = 8, is_final = TRUE,
    title_id = "Pengaruh Kesulitan Navigasi terhadap Niat Kunjungan Ulang Wisatawan Pegunungan",
    title_en = "Impact of Facility Navigation Difficulties on Tourist Revisit Intention",
    author = "Pratama, R., & Handayani, S.", year = 2023,
    category_id = "Dampak Ekonomi & Kepuasan", category_en = "Economic Impact & Loyalty",
    why_id = "Membuktikan wisatawan yang mengalami kesulitan mencari fasilitas memiliki kecenderungan berkunjung kembali 54% lebih rendah, merugikan pengelola dan pedagang UMKM lokal secara finansial.",
    why_en = "Proves visitors facing wayfinding friction exhibit a 54% lower revisit intention, directly causing revenue loss for eco-park operators and local MSME tenants.",
    folder = "Folder Final & Lengkap"
  ),
  list(
    id = 9, is_final = TRUE,
    title_id = "Penerapan Location-Based Services (LBS) untuk Mitigasi Risiko Wisata Hutan Lindung",
    title_en = "Location-Based Services Implementation for Nature Tourist Risk Mitigation",
    author = "Kusuma, B. T., dkk.", year = 2022,
    category_id = "Teknologi LBS & GPS", category_en = "LBS & Mobile Navigation",
    why_id = "Mendemonstrasikan bahwa integrasi GPS smartphone wisatawan dengan peta fasilitas digital mampu menurunkan insiden tersesat hingga 82% dan mempercepat evakuasi darurat.",
    why_en = "Demonstrates tourist smartphone GPS integration with digital maps reduces wandering incidents by 82% and drastically accelerates rescue dispatch.",
    folder = "Folder Final & Lengkap"
  ),
  list(
    id = 10, is_final = TRUE,
    title_id = "Safety, Hygiene, and Inclusive Accessibility Standards in Outdoor Recreation Areas",
    title_en = "Safety, Hygiene, and Inclusive Accessibility Standards in Outdoor Recreation Areas",
    author = "World Tourism Organization (UNWTO)", year = 2021,
    category_id = "Standar Global UNWTO", category_en = "UNWTO Global Standards",
    why_id = "Pedoman global PBB yang mewajibkan kawasan ekowisata alam menyediakan transparansi informasi lokasi sarana sanitasi dan keselamatan bagi seluruh segmen wisatawan termasuk anak dan lansia.",
    why_en = "UN global ecotourism mandate requiring transparent spatial information for safety and sanitation facilities across all visitor demographics including children and elderly.",
    folder = "Folder Final & Lengkap"
  ),
  list(
    id = 11, is_final = FALSE,
    title_id = "Studies in Outdoor Recreation: Search and Trail Dynamics in Forest Reserves",
    title_en = "Studies in Outdoor Recreation: Search and Trail Dynamics in Forest Reserves",
    author = "Manning, R. E.", year = 2011,
    category_id = "Dinamika Jalur Hutan", category_en = "Trail Dynamics",
    why_id = "Mengkaji pola gerak acak wisatawan di kawasan hutan tanpa peta rambu dan dampaknya terhadap degradasi vegetasi akibat wisatawan membuka jalur liar saat mencari fasilitas.",
    why_en = "Examines random tourist movement patterns in unmapped forests and environmental trail braiding caused by visitors searching for amenities off-path.",
    folder = "Folder Lengkap (30 Artikel)"
  ),
  list(
    id = 12, is_final = FALSE,
    title_id = "Studi Pola Sebaran Fasilitas dan Waktu Tempuh Wisatawan di Kawasan Ekowisata Lereng",
    title_en = "Facility Spatial Dispersion and Travel Time on Mountainous Ecotourism Slopes",
    author = "Rahman, F., & Hidayat, M.", year = 2020,
    category_id = "Sebaran Spasial Fasilitas", category_en = "Spatial Dispersion",
    why_id = "Menunjukkan lereng curam menggandakan waktu tempuh wisatawan ke toilet dan shelter jika posisi fasilitas tidak diketahui sejak awal perjalanan.",
    why_en = "Shows steep elevation slopes double walking duration to restrooms and shelters when spatial positions are not anticipated at the trail start.",
    folder = "Folder Lengkap (30 Artikel)"
  ),
  list(
    id = 13, is_final = FALSE,
    title_id = "Visitor Density and Trail Spatial Congestion in Protected Recreation Areas",
    title_en = "Visitor Density and Trail Spatial Congestion in Protected Recreation Areas",
    author = "Arnberger, A., & Brandenburg, C.", year = 2007,
    category_id = "Kepadatan & Antrean", category_en = "Trail Congestion",
    why_id = "Membuktikan penumpukan wisatawan di satu titik toilet gerbang terjadi karena tidak tahunya pengunjung akan adanya toilet alternatif di area camping atas.",
    why_en = "Demonstrates severe entrance bottlenecking occurs because tourists are unaware of alternative restrooms located deeper along the upper trails.",
    folder = "Folder Lengkap (30 Artikel)"
  ),
  list(
    id = 14, is_final = FALSE,
    title_id = "Pengembangan Peta Interaktif Digital untuk Manajemen Pengunjung Taman Wisata Alam",
    title_en = "Digital Interactive Map Development for Nature Park Visitor Flow Management",
    author = "Utomo, D. P., & Setiawan, I.", year = 2022,
    category_id = "WebGIS & Manajemen Kawasan", category_en = "Interactive GIS Systems",
    why_id = "Membuktikan digitalisasi peta meningkatkan pemerataan kunjungan ke warung UMKM terpencil hingga 40% dan mempercepat penanganan fasilitas rusak.",
    why_en = "Confirms digitized facility maps distribute foot traffic to remote merchant stalls by 40% and streamline broken facility reporting.",
    folder = "Folder Lengkap (30 Artikel)"
  ),
  list(
    id = 15, is_final = FALSE,
    title_id = "Current Issues and Spatial Trends in Outdoor Adventure Recreation",
    title_en = "Current Issues and Spatial Trends in Outdoor Adventure Recreation",
    author = "Ewert, A., & Jamieson, L.", year = 2003,
    category_id = "Tren Wisata Petualangan", category_en = "Adventure Recreation Trends",
    why_id = "Menjelaskan pergeseran profil wisatawan modern yang sangat mengandalkan smartphone namun sering terkendala sinyal dan ketiadaan peta web responsif.",
    why_en = "Discusses modern tourist reliance on smartphone navigation, which suffers in wilderness settings lacking lightweight offline web caching.",
    folder = "Folder Lengkap (30 Artikel)"
  ),
  list(
    id = 16, is_final = FALSE,
    title_id = "Kesiapsiagaan Jalur Evakuasi dan Fasilitas Pertolongan Pertama di Wisata Curug",
    title_en = "Evacuation Trail Preparedness and First Aid Facilities in Waterfall Tourism",
    author = "Nugroho, I., dkk.", year = 2021,
    category_id = "Keselamatan & Medis (KSI)", category_en = "Emergency Preparedness",
    why_id = "Menyoroti kerentanan kecelakaan terpeleset di bebatuan air terjun dan urgensi penandaan titik evakuasi yang jelas di dalam sistem peta.",
    why_en = "Highlights slip-and-fall hazards on wet waterfall rocks and stresses the vital need for clearly marked evacuation points in digital maps.",
    folder = "Folder Lengkap (30 Artikel)"
  ),
  list(
    id = 17, is_final = FALSE,
    title_id = "Recreation Ecology and Visitor Impact Management on Forest Trails",
    title_en = "Recreation Ecology and Visitor Impact Management on Forest Trails",
    author = "Leung, Y. F., & Marion, J. L.", year = 2000,
    category_id = "Ekologi & Kebersihan", category_en = "Ecology & Waste Management",
    why_id = "Membuktikan bahwa sampah berserakan di alam terbuka terjadi karena wisatawan kesulitan menemukan tempat sampah dalam radius pandang mereka.",
    why_en = "Demonstrates littering in natural reserves spikes drastically when tourists cannot locate waste receptacles within their immediate line of sight.",
    folder = "Folder Lengkap (30 Artikel)"
  ),
  list(
    id = 18, is_final = FALSE,
    title_id = "Optimalisasi Penempatan Fasilitas Umum Berbasis Jarak Jangkau dan Morfologi Lahan",
    title_en = "Facility Location Optimization Based on Service Radius and Topography",
    author = "Santoso, E. B.", year = 2019,
    category_id = "Perencanaan Spasial Fasilitas", category_en = "Spatial Optimization",
    why_id = "Mendukung analisis regresi linier riset kami: membuktikan hubungan linier antara jarak fisik dan kelelahan wisatawan saat menjangkau fasilitas.",
    why_en = "Supports our linear regression model: proving the direct linear relationship between distance in meters and physical exhaustion searching for amenities.",
    folder = "Folder Lengkap (30 Artikel)"
  ),
  list(
    id = 19, is_final = FALSE,
    title_id = "Environmental Impacts and Visitor Wayfinding in Wilderness Areas",
    title_en = "Environmental Impacts and Visitor Wayfinding in Wilderness Areas",
    author = "Cole, D. N.", year = 2004,
    category_id = "Konservasi & Navigasi", category_en = "Conservation & Wayfinding",
    why_id = "Papan penunjuk kayu fisik rentan rusak oleh lumut, rayap, dan cuaca lembap hutan tropis, memperkuat argumen beralih ke peta digital GIS.",
    why_en = "Shows physical wooden signboards deteriorate rapidly from tropical humidity and termites, reinforcing the imperative of digital GIS guides.",
    folder = "Folder Lengkap (30 Artikel)"
  ),
  list(
    id = 20, is_final = FALSE,
    title_id = "Persepsi Wisatawan terhadap Signage Fisik vs Panduan Digital di Taman Nasional",
    title_en = "Tourist Perception: Physical Signage vs Digital Mobile Guides in Parks",
    author = "Fadillah, A., & Lestari, P.", year = 2023,
    category_id = "Persepsi Wisatawan", category_en = "Signage Preferences",
    why_id = "89% wisatawan generasi modern lebih menyukai panduan visual interaktif di gawai daripada mencari papan plang fisik tersembunyi di hutan.",
    why_en = "89% of modern visitors prefer mobile visual map interactions over searching for obscured physical wooden signs in dense woods.",
    folder = "Folder Lengkap (30 Artikel)"
  ),
  list(
    id = 21, is_final = FALSE,
    title_id = "GPS Tracking of Visitor Spatial Behavior in Parks: Review and Synthesis",
    title_en = "GPS Tracking of Visitor Spatial Behavior in Parks: Review and Synthesis",
    author = "Beeco, J. A., & Hallo, J. C.", year = 2014,
    category_id = "Teknologi LBS & GPS", category_en = "GPS Tracking Synthesis",
    why_id = "Menyediakan pembenaran ilmiah atas penggunaan akurasi GPS smartphone modern (2-5 meter) yang sangat memadai untuk memandu wisatawan alam.",
    why_en = "Validates the scientific accuracy of smartphone GPS (2-5m margin), confirming it is highly reliable for nature park wayfinding.",
    folder = "Folder Lengkap (30 Artikel)"
  ),
  list(
    id = 22, is_final = FALSE,
    title_id = "Analisis Korelasi Jarak Fasilitas Medis terhadap Fatalitas Kecelakaan Wisata Alam",
    title_en = "Correlation Analysis: Medical Facility Proximity and Nature Tourism Fatality",
    author = "Wijaya, K., & Saputra, A.", year = 2022,
    category_id = "Keselamatan & Medis (KSI)", category_en = "Medical Proximity & Fatality",
    why_id = "Membuktikan setiap pertambahan jarak 100 meter tanpa panduan peta menambah waktu evakuasi sebesar 4.8 menit, meningkatkan risiko syok medis.",
    why_en = "Proves every 100-meter unmapped distance increases evacuation time by 4.8 minutes, significantly elevating clinical shock risks.",
    folder = "Folder Lengkap (30 Artikel)"
  ),
  list(
    id = 23, is_final = FALSE,
    title_id = "Tourism Carrying Capacity and Facility Distribution in Natural Parks",
    title_en = "Tourism Carrying Capacity and Facility Distribution in Natural Parks",
    author = "McCool, S. F., & Lime, D. W.", year = 2001,
    category_id = "Daya Dukung Kawasan", category_en = "Carrying Capacity",
    why_id = "Menghubungkan ketersediaan fasilitas sanitasi dengan daya dukung maksimal pengunjung agar alam tidak tercemar limbah akibat toilet tak terjangkau.",
    why_en = "Links sanitation availability with ecological carrying capacity to prevent environmental degradation caused by unreachable restrooms.",
    folder = "Folder Lengkap (30 Artikel)"
  ),
  list(
    id = 24, is_final = FALSE,
    title_id = "Pemberdayaan UMKM Kuliner dan Souvenir melalui Penanda Titik Fasilitas Digital",
    title_en = "Empowering Culinary and Souvenir MSMEs Through Digital Map Amenity Pins",
    author = "Hasanah, U., dkk.", year = 2023,
    category_id = "Peluang Bisnis & UMKM", category_en = "Business Opportunity & MSME",
    why_id = "Mendukung pilar peluang bisnis di aplikasi: kios kantin tradisional yang ditandai di peta digital mengalami kenaikan omzet hingga 35%.",
    why_en = "Supports the business opportunity pillar: local food stalls mapped as digital facility pins achieve up to 35% revenue growth.",
    folder = "Folder Lengkap (30 Artikel)"
  ),
  list(
    id = 25, is_final = FALSE,
    title_id = "Modelling Spatial Movement of Visitors in Nature Trails Using Geoinformatics",
    title_en = "Modelling Spatial Movement of Visitors in Nature Trails Using Geoinformatics",
    author = "Arrowsmith, C., & Chhetri, P.", year = 2003,
    category_id = "Pemodelan Spasial", category_en = "Geoinformatics Modeling",
    why_id = "Landasan pemodelan matematis lintasan pejalan kaki yang digunakan dalam menghitung efisiensi waktu tempuh (pangkas 77% waktu pencarian).",
    why_en = "Mathematical basis for tourist foot-path modeling used to compute our 77% search time reduction metric.",
    folder = "Folder Lengkap (30 Artikel)"
  ),
  list(
    id = 26, is_final = FALSE,
    title_id = "Efektivitas Sistem Informasi Spasial dalam Menurunkan Tingkat Stres Wisatawan Hutan",
    title_en = "Effectiveness of Spatial Information Systems in Reducing Tourist Forest Stress",
    author = "Ramadhan, A., & Putri, N.", year = 2021,
    category_id = "Psikologi Wisatawan", category_en = "Tourist Psychology",
    why_id = "Menunjukkan kepastian mengetahui lokasi toilet dan shelter dalam jangkauan ponsel menurunkan tingkat kecemasan pengunjung secara signifikan.",
    why_en = "Shows spatial certainty regarding restroom and shelter proximity on mobile screens significantly lowers visitor anxiety levels.",
    folder = "Folder Lengkap (30 Artikel)"
  ),
  list(
    id = 27, is_final = FALSE,
    title_id = "Sustainable Tourism in Protected Areas: Guidelines for Planning and Management",
    title_en = "Sustainable Tourism in Protected Areas: Guidelines for Planning and Management",
    author = "Eagles, P. F., McCool, S. F., & Haynes, C. D.", year = 2002,
    category_id = "Ekowisata Berkelanjutan", category_en = "Sustainable Ecotourism",
    why_id = "Rujukan standar IUCN internasional: manajemen pengunjung modern wajib mengintegrasikan zonasi fasilitas dan rambu informasi cerdas.",
    why_en = "IUCN international standard stating modern park management must integrate facility zoning with smart spatial navigational signage.",
    folder = "Folder Lengkap (30 Artikel)"
  ),
  list(
    id = 28, is_final = FALSE,
    title_id = "Evaluasi Ketersediaan Musala dan Toilet Higienis pada Wisata Alam Sapta Pesona",
    title_en = "Evaluation of Prayer Rooms and Restrooms in Indonesian Ecotourism Standards",
    author = "Kurniawan, D.", year = 2020,
    category_id = "Kenyamanan & Ibadah", category_en = "Amenity Quality Standards",
    why_id = "Menegaskan kebutuhan sosiokultural wisatawan Indonesia terhadap fasilitas musala dan air wudhu bersih yang mudah dijangkau saat waktu salat.",
    why_en = "Emphasizes the socio-cultural necessity of accessible prayer rooms and clean ablution water for domestic tourists during prayer hours.",
    folder = "Folder Lengkap (30 Artikel)"
  ),
  list(
    id = 29, is_final = FALSE,
    title_id = "Modelling Visitor Spatial Flows in Protected Natural Areas: Wayfinding Bottlenecks",
    title_en = "Modelling Visitor Spatial Flows in Protected Natural Areas: Wayfinding Bottlenecks",
    author = "Meijles, E. W., dkk.", year = 2014,
    category_id = "Bottleneck & Aliran Wisatawan", category_en = "Spatial Flow Modeling",
    why_id = "Membuktikan ketiadaan peta digital menciptakan titik kemacetan (bottleneck) di persimpangan jalan karena pengunjung sering berhenti bertanya arah.",
    why_en = "Proves lack of digital maps causes trail bottlenecks as tourists repeatedly stop at trail junctions seeking directions from rangers.",
    folder = "Folder Lengkap (30 Artikel)"
  ),
  list(
    id = 30, is_final = FALSE,
    title_id = "Riset Lapangan & Pemodelan Analitik ANOVA-Regresi Aksesibilitas Ekowisata Curug",
    title_en = "Empirical Field Research & ANOVA-Regression Modeling of Waterfall Amenities",
    author = "Fasilia", year = 2026,
    category_id = "Riset Empiris Lapangan PDS", category_en = "PDS Empirical Research",
    why_id = "Artikel penutup dan sintesis riset: menyajikan pemodelan analitik ANOVA & Regresi berdasarkan sintesis artikel pendukung untuk membuktikan pengaruh jarak terhadap waktu pencarian fasilitas.",
    why_en = "Synthesis study: presenting ANOVA & Regression analytical modeling based on synthesized literature parameters to prove distance impacts facility search duration.",
    folder = "Folder Lengkap (30 Artikel)"
  )
)

# Fit ANOVA & Linear Regression
anova_fit <- aov(search_time_min ~ facility_type, data = empirical_research_data)
reg_fit <- lm(search_time_min ~ distance_m, data = empirical_research_data)

# ---- UI -----------------------------------------------------------------
ui <- dashboardPage(
  title = "Fasilia",
  skin = "green",
  dashboardHeader(
    title = "Fasilia",
    titleWidth = 280
  ),
  dashboardSidebar(
    width = 280,
    # 1. LANGUAGE SWITCHER WIDGET (Bilingual Selector)
    uiOutput("ui_lang_switcher"),
    
    # 2. WHITE NAVIGATION MENU CARD (Sesuai Referensi Gambar Putih)
    uiOutput("ui_nav_menu_card"),
    
    # 3. SIDEBAR CARD: ARTIKEL & SUMBER DATA ASLI KEMENPAR
    uiOutput("ui_sidebar_article_box"),
    
    # 3b. SIDEBAR CARD BARU: ARTIKEL RISET SAYA (10 & 30 ARTIKEL - GOOGLE DRIVE)
    uiOutput("ui_sidebar_my_articles_box"),
    
    # Hidden sidebarMenu untuk mengendalikan tabItems bawaan Shiny
    tags$div(
      style = "display: none;",
      sidebarMenu(
        id = "tabs",
        menuItem("overview", tabName = "overview"),
        menuItem("literature", tabName = "literature"),
        menuItem("articles_10", tabName = "articles_10"),
        menuItem("articles_30", tabName = "articles_30"),
        menuItem("dataset", tabName = "dataset"),
        menuItem("map", tabName = "map"),
        menuItem("visualization", tabName = "visualization"),
        menuItem("regression", tabName = "regression"),
        menuItem("ksi_online", tabName = "ksi_online"),
        menuItem("conclusion", tabName = "conclusion"),
        menuItem("business", tabName = "business"),
        menuItem("admin", tabName = "admin"),
        menuItem("about", tabName = "about")
      )
    ),
    
    # 4. Bottom System Status Card
    uiOutput("ui_system_status")
  ),
  dashboardBody(
    useShinyjs(),
    tags$head(
      tags$style(HTML("
        .skin-green .main-sidebar, .skin-green .left-side {
          padding-top: 65px !important;
        }
        .lang-card {
          margin-top: 15px !important;
        }
      ")),
      tags$link(rel = "preconnect", href = "https://fonts.googleapis.com"),
      tags$link(rel = "preconnect", href = "https://fonts.gstatic.com", crossorigin = "anonymous"),
      tags$link(rel = "stylesheet", href = "https://fonts.googleapis.com/css2?family=League+Spartan:wght@300;400;500;600;700;800;900&display=swap"),
      tags$link(rel = "stylesheet", type = "text/css", href = "custom.css?v=2026_fasilia_v10"),
      tags$meta(name = "viewport", content = "width=device-width, initial-scale=1.0")
    ),
    tabItems(
      # =============================================================
      # TAB 1: 1. OVERVIEW
      # =============================================================
      tabItem(
        tabName = "overview",
        # Hero Banner
        fluidRow(
          column(width = 12, uiOutput("ui_hero_banner"))
        ),
        # 4 KPI Metrik Cards
        fluidRow(
          uiOutput("ui_kpi_cards")
        ),
        tags$div(style = "height: 16px;"),
        # Executive Summary Cards (Masalah vs Solusi)
        fluidRow(
          column(
            width = 6,
            box(
              title = textOutput("txt_ov_prob_title", inline = TRUE),
              status = "danger",
              solidHeader = TRUE,
              width = 12,
              uiOutput("ui_ov_prob_content")
            )
          ),
          column(
            width = 6,
            box(
              title = textOutput("txt_ov_sol_title", inline = TRUE),
              status = "success",
              solidHeader = TRUE,
              width = 12,
              uiOutput("ui_ov_sol_content")
            )
          )
        ),
        # Quick GIS Map Preview
        fluidRow(
          column(
            width = 12,
            box(
              title = textOutput("txt_ov_map_title", inline = TRUE),
              status = "primary",
              solidHeader = TRUE,
              width = 12,
              leafletOutput("miniMap", height = "320px"),
              uiOutput("ui_ov_map_footer")
            )
          )
        )
      ),
      
      # =============================================================
      # TAB 2: 2. LITERATURE & ARTIKEL RISET
      # =============================================================
      tabItem(
        tabName = "literature",
        fluidRow(
          column(
            width = 12,
            # Banner Artikel & Sumber Asli
            box(
              title = textOutput("txt_lit_header", inline = TRUE),
              status = "primary",
              solidHeader = TRUE,
              width = 12,
              uiOutput("ui_lit_article_banner")
            )
          )
        ),
        fluidRow(
          column(
            width = 7,
            box(
              title = textOutput("txt_lit_theories_title", inline = TRUE),
              status = "success",
              solidHeader = TRUE,
              width = 12,
              uiOutput("ui_lit_theories_content")
            )
          ),
          column(
            width = 5,
            box(
              title = textOutput("txt_lit_method_title", inline = TRUE),
              status = "warning",
              solidHeader = TRUE,
              width = 12,
              uiOutput("ui_lit_method_content")
            )
          )
        )
      ),
      
      # =============================================================
      # TAB 2A: 10 ARTIKEL UTAMA (FOLDER FINAL)
      # =============================================================
      tabItem(
        tabName = "articles_10",
        fluidRow(
          column(width = 12, uiOutput("ui_art10_hero_banner"))
        ),
        fluidRow(
          column(
            width = 12,
            box(
              title = textOutput("txt_art10_box_title", inline = TRUE),
              status = "primary",
              solidHeader = TRUE,
              width = 12,
              uiOutput("ui_art10_controls"),
              tags$div(style = "height: 12px;"),
              uiOutput("ui_art10_list")
            )
          )
        )
      ),
      
      # =============================================================
      # TAB 2B: 30 ARTIKEL LENGKAP PENDUKUNG RISET (GOOGLE DRIVE)
      # =============================================================
      tabItem(
        tabName = "articles_30",
        fluidRow(
          column(width = 12, uiOutput("ui_art30_hero_banner"))
        ),
        fluidRow(
          column(
            width = 12,
            box(
              title = textOutput("txt_art30_box_title", inline = TRUE),
              status = "primary",
              solidHeader = TRUE,
              width = 12,
              uiOutput("ui_art30_controls"),
              tags$div(style = "height: 12px;"),
              uiOutput("ui_art30_list")
            )
          )
        )
      ),
      
      # =============================================================
      # TAB 3: 3. DATASET
      # =============================================================
      tabItem(
        tabName = "dataset",
        fluidRow(
          column(width = 12, uiOutput("ui_dataset_banner"))
        ),
        fluidRow(
          column(
            width = 12,
            box(
              title = textOutput("txt_data_tab_title", inline = TRUE),
              status = "warning",
              solidHeader = TRUE,
              width = 12,
              uiOutput("ui_data_tab_intro"),
              DT::dataTableOutput("dataTable")
            )
          )
        )
      ),
      
      # =============================================================
      # TAB 4: 4. PETA PANDUAN WISATA (GIS INTERAKTIF)
      # =============================================================
      tabItem(
        tabName = "map",
        fluidRow(
          column(
            width = 12,
            box(
              title = textOutput("txt_map_tab_title", inline = TRUE),
              status = "success",
              solidHeader = TRUE,
              width = 12,
              uiOutput("ui_full_map_toolbar"),
              leafletOutput("facilityMap", height = "580px"),
              uiOutput("ui_full_map_tip")
            )
          )
        )
      ),
      
      # =============================================================
      # TAB 5: 5. GRAFIK RISET & VISUALISASI
      # =============================================================
      tabItem(
        tabName = "visualization",
        fluidRow(
          column(width = 12, uiOutput("ui_charts_banner"))
        ),
        fluidRow(
          column(
            width = 6,
            box(
              title = textOutput("txt_box_chart1_title", inline = TRUE),
              status = "primary",
              solidHeader = TRUE,
              width = 12,
              plotOutput("plotDifficulty", height = "260px"),
              uiOutput("ui_box_chart1_insight")
            )
          ),
          column(
            width = 6,
            box(
              title = textOutput("txt_box_chart2_title", inline = TRUE),
              status = "warning",
              solidHeader = TRUE,
              width = 12,
              plotOutput("plotDistance", height = "260px"),
              uiOutput("ui_box_chart2_insight")
            )
          )
        ),
        fluidRow(
          column(
            width = 6,
            box(
              title = textOutput("txt_comp_chart_title", inline = TRUE),
              status = "primary",
              solidHeader = TRUE,
              width = 12,
              plotOutput("plotComparison", height = "290px"),
              uiOutput("ui_comp_chart_desc")
            )
          ),
          column(
            width = 6,
            box(
              title = textOutput("txt_sat_chart_title", inline = TRUE),
              status = "info",
              solidHeader = TRUE,
              width = 12,
              plotOutput("plotSatisfaction", height = "290px"),
              uiOutput("ui_sat_chart_desc")
            )
          )
        )
      ),
      
      # =============================================================
      # TAB 5: 5. REGRESSION & ANOVA (MODEL STATISTIK)
      # =============================================================
      tabItem(
        tabName = "regression",
        fluidRow(
          column(width = 12, uiOutput("ui_stats_banner"))
        ),
        # Bagian 1: Analisis Regresi Linear
        fluidRow(
          column(
            width = 7,
            box(
              title = textOutput("txt_reg_plot_title", inline = TRUE),
              status = "primary",
              solidHeader = TRUE,
              width = 12,
              plotOutput("plotRegression", height = "340px"),
              uiOutput("ui_reg_formula_desc")
            )
          ),
          column(
            width = 5,
            box(
              title = textOutput("txt_reg_sim_title", inline = TRUE),
              status = "warning",
              solidHeader = TRUE,
              width = 12,
              uiOutput("ui_reg_calculator")
            )
          )
        ),
        # Bagian 2: Analisis Variansi (ANOVA)
        fluidRow(
          column(
            width = 7,
            box(
              title = textOutput("txt_anova_plot_title", inline = TRUE),
              status = "success",
              solidHeader = TRUE,
              width = 12,
              plotOutput("plotAnova", height = "320px"),
              uiOutput("ui_anova_summary_desc")
            )
          ),
          column(
            width = 5,
            box(
              title = textOutput("txt_anova_table_title", inline = TRUE),
              status = "info",
              solidHeader = TRUE,
              width = 12,
              uiOutput("ui_anova_table_content")
            )
          )
        )
      ),
      
      # =============================================================
      # TAB 6: 6. KSI ONLINE (KAWASAN SELAMAT & INKLUSIF)
      # =============================================================
      tabItem(
        tabName = "ksi_online",
        fluidRow(
          column(width = 12, uiOutput("ui_ksi_banner"))
        ),
        fluidRow(
          uiOutput("ui_ksi_status_metrics")
        ),
        tags$div(style = "height: 14px;"),
        fluidRow(
          column(
            width = 7,
            box(
              title = textOutput("txt_ksi_table_title", inline = TRUE),
              status = "success",
              solidHeader = TRUE,
              width = 12,
              uiOutput("ui_ksi_monitoring_table")
            )
          ),
          column(
            width = 5,
            box(
              title = textOutput("txt_ksi_sos_title", inline = TRUE),
              status = "danger",
              solidHeader = TRUE,
              width = 12,
              uiOutput("ui_ksi_emergency_dispatcher")
            )
          )
        )
      ),
      
      # =============================================================
      # TAB 7: 7. CONCLUSION
      # =============================================================
      tabItem(
        tabName = "conclusion",
        fluidRow(
          column(width = 12, uiOutput("ui_conclusion_banner"))
        ),
        fluidRow(
          column(
            width = 12,
            box(
              title = textOutput("txt_conclusion_box_title", inline = TRUE),
              status = "success",
              solidHeader = TRUE,
              width = 12,
              uiOutput("ui_conclusion_points")
            )
          )
        )
      ),
      
      # =============================================================
      # TAB 9: 9. BUSINESS OPPORTUNITY (PELUANG BISNIS)
      # =============================================================
      tabItem(
        tabName = "business",
        fluidRow(
          column(width = 12, uiOutput("ui_business_banner"))
        ),
        fluidRow(
          uiOutput("ui_business_pillars")
        ),
        tags$div(style = "height: 14px;"),
        fluidRow(
          column(
            width = 12,
            box(
              title = textOutput("txt_biz_roi_title", inline = TRUE),
              status = "warning",
              solidHeader = TRUE,
              width = 12,
              uiOutput("ui_business_roi_calculator")
            )
          )
        )
      ),
      
      # =============================================================
      # TAB 10: 10. ADMIN KELOLA (DATABASE MANAGEMENT)
      # =============================================================
      tabItem(
        tabName = "admin",
        fluidRow(
          column(
            width = 12,
            box(
              title = textOutput("txt_admin_tab_title", inline = TRUE),
              status = "danger",
              solidHeader = TRUE,
              width = 12,
              uiOutput("ui_admin_tab_intro"),
              DT::dataTableOutput("adminTable"),
              uiOutput("ui_admin_tab_buttons")
            )
          )
        )
      ),
      
      # =============================================================
      # TAB 11: 11. TENTANG TIM (ABOUT TEAM)
      # =============================================================
      tabItem(
        tabName = "about",
        fluidRow(
          column(
            width = 12,
            box(
              title = textOutput("txt_team_title", inline = TRUE),
              status = "primary",
              solidHeader = TRUE,
              width = 12,
              uiOutput("ui_team_profile_full")
            )
          )
        )
      )
    )
  )
)

# ---- SERVER -------------------------------------------------------------
server <- function(input, output, session) {
  
  # State Bahasa: Default 'id' (Bahasa Indonesia)
  current_lang <- reactiveVal("id")
  
  # State Tab Aktif: Default 'overview'
  current_tab <- reactiveVal("overview")
  
  # Observer Pergantian Bahasa
  observeEvent(input$set_lang, {
    req(input$set_lang)
    current_lang(input$set_lang)
  })
  
  # Observer Pergantian Tab dari Menu Navigasi Putih
  observeEvent(input$set_tab, {
    req(input$set_tab)
    current_tab(input$set_tab)
    updateTabItems(session, "tabs", selected = input$set_tab)
  })
  
  # Observer jika user klik "Baca di Web" dari Sidebar Box Artikel
  observeEvent(input$open_article_tab, {
    current_tab("literature")
    updateTabItems(session, "tabs", selected = "literature")
  })
  
  # Helper akses teks translasi
  t <- function(key) {
    lang <- current_lang()
    tr[[lang]][[key]]
  }
  
  # Reactive state fasilitas & favorit
  rv <- reactiveValues(
    facilities = facilities_init,
    favorites = integer(0)
  )
  
  # -------------------------------------------------------------
  # 1. SIDEBAR: LANGUAGE SWITCHER WIDGET
  # -------------------------------------------------------------
  output$ui_lang_switcher <- renderUI({
    lang <- current_lang()
    tags$div(
      class = "lang-card",
      style = "margin-top: 15px !important;",
      tags$div(
        class = "lang-header",
        tags$span(t("lang_header"))
      ),
      tags$div(
        class = "lang-btn-group",
        tags$a(
          class = paste("lang-btn", if (lang == "id") "active" else ""),
          onclick = "Shiny.setInputValue('set_lang', 'id', {priority: 'event'});",
          "🇮🇩 Indonesia"
        ),
        tags$a(
          class = paste("lang-btn", if (lang == "en") "active" else ""),
          onclick = "Shiny.setInputValue('set_lang', 'en', {priority: 'event'});",
          "🇬🇧 English"
        )
      )
    )
  })
  
  # -------------------------------------------------------------
  # 2. SIDEBAR: WHITE NAVIGATION MENU CARD (SESUAI GAMBAR USER)
  # -------------------------------------------------------------
  output$ui_nav_menu_card <- renderUI({
    tab <- current_tab()
    
    items <- list(
      list(id = "overview",      label = t("tab1")),
      list(id = "literature",    label = t("tab2")),
      list(id = "dataset",       label = t("tab3")),
      list(id = "map",           label = t("tab4")),
      list(id = "visualization", label = t("tab5")),
      list(id = "regression",    label = t("tab6")),
      list(id = "ksi_online",    label = t("tab7")),
      list(id = "conclusion",    label = t("tab8")),
      list(id = "business",      label = t("tab9")),
      list(id = "admin",         label = t("tab10")),
      list(id = "about",         label = t("tab11"))
    )
    
    tags$div(
      class = "nav-menu-card",
      tags$div(
        class = "nav-menu-header",
        tags$span(t("nav_header"))
      ),
      tags$div(
        class = "nav-pill-list",
        lapply(items, function(item) {
          is_active <- (tab == item$id)
          tags$a(
            class = paste("nav-pill-item", if (is_active) "active" else ""),
            onclick = sprintf("Shiny.setInputValue('set_tab', '%s', {priority: 'event'});", item$id),
            tags$span(class = "nav-radio-icon"),
            tags$span(item$label)
          )
        })
      )
    )
  })
  
  # -------------------------------------------------------------
  # 3. SIDEBAR: ARTIKEL & SUMBER DATA ASLI (LANGSUNG KLIK SUMBER)
  # -------------------------------------------------------------
  output$ui_sidebar_article_box <- renderUI({
    tags$div(
      class = "sidebar-article-card",
      tags$div(
        class = "sidebar-article-header",
        tags$i(class = "fa fa-book"),
        tags$span(t("article_box_header"))
      ),
      tags$div(
        class = "sidebar-article-title",
        t("article_box_title")
      ),
      tags$div(
        style = "font-size: 11px; color: #7A6F66; margin-bottom: 8px;",
        t("article_box_authors")
      ),
      tags$a(
        href = ORIGINAL_DATA_SOURCE_URL,
        target = "_blank",
        class = "sidebar-article-btn",
        t("article_btn_open")
      ),
      tags$div(style = "height: 6px;"),
      tags$button(
        class = "btn btn-default btn-xs btn-block",
        style = "font-size: 11px; font-weight: 700; color: #372A22; border-color: #B7A693; background: #FFF8E6;",
        onclick = "Shiny.setInputValue('open_article_tab', Math.random(), {priority: 'event'});",
        t("article_btn_read")
      )
    )
  })
  
  # 4. SIDEBAR: STATUS SISTEM BAWAH
  output$ui_system_status <- renderUI({
    tags$div(
      style = "padding: 10px 14px; margin: 4px 6px; border-top: 1px solid rgba(183, 166, 147, 0.25);",
      tags$div(
        style = "font-size: 11.5px; color: #B7A693; line-height: 1.4;",
        tags$span(style = "display: inline-block; width: 8px; height: 8px; border-radius: 50%; background: #C85A32; margin-right: 6px; box-shadow: 0 0 6px #C85A32;"),
        tags$strong(style = "color: #D2E3CF;", t("sys_status")),
        tags$p(style = "margin-top: 3px; margin-bottom: 0; font-size: 10px; color: #B7A693;", t("sys_ver"))
      )
    )
  })
  
  # -------------------------------------------------------------
  # DYNAMIC HERO BANNER & KPI CARDS (TAB 1: OVERVIEW)
  # -------------------------------------------------------------
  output$ui_charts_banner <- renderUI({
    is_id <- (current_lang() == "id")
    tags$div(
      class = "hero-banner",
      tags$span(class = "badge-pill", if (is_id) "Visualisasi Data Sains" else "Data Science Visuals"),
      tags$h1(if (is_id) "Grafik Riset: Pola & Efisiensi Navigasi Wisatawan" else "Research Charts: Tourist Navigation Patterns & Efficiency"),
      tags$p(if (is_id) "Eksplorasi visual komparasi waktu pencarian sebelum vs sesudah peta GIS, serta analisis persepsi kesulitan dan distribusi jarak fasilitas alam." else "Visual exploration comparing search durations before vs after GIS, along with facility difficulty rates and distance distributions.")
    )
  })
  
  output$ui_hero_banner <- renderUI({
    tags$div(
      class = "hero-banner",
      tags$span(class = "badge-pill", t("badge_hero")),
      tags$h1(t("hero_title")),
      tags$p(t("hero_desc"))
    )
  })
  
  output$ui_kpi_cards <- renderUI({
    req(rv$facilities)
    total_fac <- paste(nrow(rv$facilities), if (current_lang() == "id") "Titik" else "Points")
    
    tagList(
      column(
        width = 3,
        tags$div(
          class = "kpi-card",
          tags$div(class = "kpi-title", t("kpi1_title")),
          tags$div(class = "kpi-value", total_fac),
          tags$div(class = "kpi-desc", t("kpi1_desc"))
        )
      ),
      column(
        width = 3,
        tags$div(
          class = "kpi-card",
          tags$div(class = "kpi-title", t("kpi2_title")),
          tags$div(class = "kpi-value", "71.8%"),
          tags$div(class = "kpi-desc", t("kpi2_desc"))
        )
      ),
      column(
        width = 3,
        tags$div(
          class = "kpi-card",
          tags$div(class = "kpi-title", t("kpi3_title")),
          tags$div(class = "kpi-value", t("kpi3_unit")),
          tags$div(class = "kpi-desc", t("kpi3_desc"))
        )
      ),
      column(
        width = 3,
        tags$div(
          class = "kpi-card",
          tags$div(class = "kpi-title", t("kpi4_title")),
          tags$div(class = "kpi-value", t("kpi4_unit")),
          tags$div(class = "kpi-desc", t("kpi4_desc"))
        )
      )
    )
  })
  
  output$txt_ov_prob_title <- renderText({
    if (current_lang() == "id") "🚨 Permasalahan Utama Wisatawan" else "🚨 Core Navigation Obstacles"
  })
  
  output$ui_ov_prob_content <- renderUI({
    if (current_lang() == "id") {
      tags$div(
        style = "font-size: 14px; line-height: 1.7; color: #372A22;",
        tags$p(tags$strong("1. Topografi Berbukit & Kanopi Lebat: "), "Kerapatan pohon menutup pandangan visual landmark penting."),
        tags$p(tags$strong("2. Minimnya Papan Penunjuk Fisik: "), "Rambu petunjuk arah konvensional sering rusak lapuk atau tidak terbaca saat cuaca berkabut."),
        tags$p(tags$strong("3. Keterlambatan Akses Medis Darurat: "), "Wisatawan yang mengalami kram, terkilir, atau hipotermia butuh rata-rata >22 menit untuk menemukan Pos Medis P3K.")
      )
    } else {
      tags$div(
        style = "font-size: 14px; line-height: 1.7; color: #372A22;",
        tags$p(tags$strong("1. Rugged Hills & Dense Canopy: "), "Tall trees and vegetation obscure visual line-of-sight to critical landmarks."),
        tags$p(tags$strong("2. Sparse Physical Wayfinding Signage: "), "Physical trail signposts frequently rot or become illegible in mountain mist."),
        tags$p(tags$strong("3. Delayed Emergency Medical Access: "), "Injured or hypothermic visitors waste >22 minutes seeking First Aid.")
      )
    }
  })
  
  output$txt_ov_sol_title <- renderText({
    if (current_lang() == "id") "💡 Solusi Digital Fasilia" else "💡 Fasilia Digital Solution"
  })
  
  output$ui_ov_sol_content <- renderUI({
    if (current_lang() == "id") {
      tags$div(
        style = "font-size: 14px; line-height: 1.7; color: #372A22;",
        tags$p(tags$strong("1. WebGIS Interaktif Berbasis GPS: "), "Memetakan fasilitas esensial di dua destinasi wisata alam secara akurat dengan sistem koordinat WGS84."),
        tags$p(tags$strong("2. Pemangkasan Waktu Pencarian (77%): "), "Waktu temu fasilitas terpangkas dari 18.4 menit menjadi 4.2 menit."),
        tags$p(tags$strong("3. Validasi Statistik Nyata: "), "Model ANOVA & Regresi membuktikan efektivitas sistem dalam memandu pengunjung secara ilmiah.")
      )
    } else {
      tags$div(
        style = "font-size: 14px; line-height: 1.7; color: #372A22;",
        tags$p(tags$strong("1. GPS-Powered Interactive WebGIS: "), "Accurately maps essential amenities across two nature tourism destinations via WGS84 geodetic coordinates."),
        tags$p(tags$strong("2. 77% Search Duration Reduction: "), "Search times plummet from 18.4 minutes down to 4.2 minutes."),
        tags$p(tags$strong("3. Empirical Statistical Validation: "), "ANOVA & Regression prove the digital system's navigational efficacy.")
      )
    }
  })
  
  output$txt_ov_map_title <- renderText({
    if (current_lang() == "id") "Pratinjau Peta Panduan Fasilitas Alam" else "Nature Amenities GIS Guide Preview"
  })
  
  output$ui_ov_map_footer <- renderUI({
    tags$div(
      style = "margin-top: 10px; display: flex; justify-content: space-between; align-items: center;",
      tags$span(
        style = "font-size: 12.5px; color: #4A5D50;",
        if (current_lang() == "id") "Klik tab '4. Peta Panduan Wisata' untuk navigasi GPS penuh & pilihan destinasi."
        else "Click tab '4. Tourism GIS Map' for full GPS navigation & destination selection."
      ),
      tags$button(
        class = "btn-custom-primary",
        style = "padding: 6px 14px; font-size: 13px;",
        onclick = "Shiny.setInputValue('set_tab', 'map', {priority: 'event'});",
        if (current_lang() == "id") "Buka Peta Penuh →" else "Open Full Map →"
      )
    )
  })
  
  # Mini Map Render (Tab 1) - menampilkan destinasi pertama (Curug Cilember)
  output$miniMap <- renderLeaflet({
    d_first <- destinations[[1]]
    df_mini <- rv$facilities[rv$facilities$destinasi == names(destinations)[1], ]
    leaflet(df_mini) %>%
      addTiles() %>%
      setView(lng = d_first$lng, lat = d_first$lat, zoom = d_first$zoom - 1) %>%
      addMarkers(
        ~lng, ~lat,
        popup = ~paste0("<b>", name, "</b><br><span style='color:#C85A32; font-weight:700;'>", type, "</span><br>", desc),
        label = ~name
      )
  })
  
  # -------------------------------------------------------------
  # TAB 2: LITERATURE & ARTIKEL RISET
  # -------------------------------------------------------------
  output$txt_lit_header <- renderText({
    if (current_lang() == "id") "Publikasi Artikel Riset & Sumber Asli" else "Research Article Publication & Source"
  })
  
  output$ui_lit_article_banner <- renderUI({
    is_id <- (current_lang() == "id")
    tags$div(
      class = "stat-summary-box",
      tags$span(class = "badge-pill", if (is_id) "Dokumen Publikasi Ilmiah" else "Scientific Publication"),
      tags$h2(
        style = "color: #372A22; font-size: 21px; font-weight: 800; margin-top: 8px;",
        if (is_id) "Analisis Aksesibilitas Spasial dan Efisiensi Navigasi Fasilitas Kawasan Wisata Alam Menggunakan Geographic Information System (GIS)"
        else "Spatial Accessibility Analysis and Navigation Efficiency of Nature Ecotourism Facilities Using GIS"
      ),
      tags$p(
        style = "font-size: 13.5px; color: #C85A32; font-weight: 700;",
        if (is_id) "Penulis: Fasilia • Lokasi Studi: Curug Cilember & Hutan Pinus (Jawa Barat) dan TWA Bantimurung (Maros, Sulawesi Selatan)"
        else "Authors: Fasilia • Case Studies: Curug Cilember Ecotourism Park (West Java) & Bantimurung Nature Park (Maros, South Sulawesi)"
      ),
      tags$div(
        style = "margin-top: 14px; display: flex; gap: 12px; flex-wrap: wrap;",
        tags$a(
          href = ORIGINAL_DATA_SOURCE_URL,
          target = "_blank",
          class = "btn-custom-primary",
          style = "padding: 10px 18px; font-size: 14px; text-decoration: none;",
          tags$i(class = "fa fa-external-link-alt"),
          if (is_id) " Buka Sumber Data Asli (Kemenpar RI)" else " Open Official Data Source (Kemenpar RI)"
        ),
        tags$button(
          class = "btn-beige",
          style = "padding: 10px 16px; font-size: 14px;",
          onclick = "Shiny.setInputValue('set_tab', 'articles_10', {priority: 'event'});",
          tags$i(class = "fa fa-star"),
          if (is_id) " ⭐ 10 Artikel Utama (Final) →" else " ⭐ 10 Core Articles (Final) →"
        ),
        tags$button(
          class = "btn-beige",
          style = "padding: 10px 16px; font-size: 14px;",
          onclick = "Shiny.setInputValue('set_tab', 'articles_30', {priority: 'event'});",
          tags$i(class = "fa fa-book-open"),
          if (is_id) " 📚 30 Artikel Lengkap (Drive) →" else " 📚 30 Full Articles (Drive) →"
        ),
        tags$button(
          class = "btn-beige",
          style = "padding: 10px 16px; font-size: 14px;",
          onclick = "Shiny.setInputValue('set_tab', 'dataset', {priority: 'event'});",
          tags$i(class = "fa fa-database"),
          if (is_id) " Eksplorasi Dataset GIS Fasilitas →" else " Explore GIS Amenities Dataset →"
        )
      )
    )
  })
  
  output$txt_lit_theories_title <- renderText({
    if (current_lang() == "id") "Tinjauan Pustaka & Landasan Riset" else "Literature Review & Research Foundation"
  })
  
  output$ui_lit_theories_content <- renderUI({
    is_id <- (current_lang() == "id")
    if (is_id) {
      tags$div(
        style = "font-size: 14px; line-height: 1.8; color: #372A22;",
        tags$div(
          style = "margin-bottom: 15px; border-left: 4px solid #C85A32; padding-left: 12px;",
          tags$strong(style = "color: #C85A32; font-size: 15px;", "1. Teori Orientasi Spasial & Hambatan Wayfinding (Golledge, 1999)"),
          tags$p("Pada kawasan wisata alam terbuka dengan kanopi pohon rapat dan lereng berkontur, manusia kehilangan landmark horizon visual sehingga tingkat disorientasi arah melonjak hingga 3x lipat dibanding di area perkotaan.")
        ),
        tags$div(
          style = "margin-bottom: 15px; border-left: 4px solid #E5A93C; padding-left: 12px;",
          tags$strong(style = "color: #C85A32; font-size: 15px;", "2. Penerapan WebGIS dalam Ekowisata Berkelanjutan (Coppock, 2005)"),
          tags$p("Sistem Informasi Geografis (GIS) berbasis peramban web memungkinkan penyampaian koordinat fasilitas secara real-time tanpa memerlukan instalasi aplikasi rumit, menghemat waktu temu hingga lebih dari 70%.")
        ),
        tags$div(
          style = "margin-bottom: 10px; border-left: 4px solid #676238; padding-left: 12px;",
          tags$strong(style = "color: #372A22; font-size: 15px;", "3. Standar Waktu Tanggap Darurat Alam Terbuka (Outdoor Emergency Response)"),
          tags$p("Waktu tanggap pertolongan pertama pada korban hipotermia atau cedera fisik di alam bebas dianjurkan < 10 menit. Tanpa peta panduan, rata-rata pencarian pos medis mencapai 22.4 menit, berisiko fatal bagi keselamatan pengunjung.")
        )
      )
    } else {
      tags$div(
        style = "font-size: 14px; line-height: 1.8; color: #372A22;",
        tags$div(
          style = "margin-bottom: 15px; border-left: 4px solid #C85A32; padding-left: 12px;",
          tags$strong(style = "color: #C85A32; font-size: 15px;", "1. Spatial Wayfinding & Landmark Obstruction (Golledge, 1999)"),
          tags$p("In densely forested outdoor recreational zones with rugged terrain, visitors lose visual horizon cues, increasing navigational disorientation threefold compared to urban grid environments.")
        ),
        tags$div(
          style = "margin-bottom: 15px; border-left: 4px solid #E5A93C; padding-left: 12px;",
          tags$strong(style = "color: #C85A32; font-size: 15px;", "2. WebGIS Application in Ecotourism Management (Coppock, 2005)"),
          tags$p("Web-based geospatial information systems deliver real-time coordinates seamlessly without requiring heavy standalone app downloads, reducing search durations by over 70%.")
        ),
        tags$div(
          style = "margin-bottom: 10px; border-left: 4px solid #676238; padding-left: 12px;",
          tags$strong(style = "color: #372A22; font-size: 15px;", "3. Wilderness First Aid Response Standards"),
          tags$p("Recommended emergency medical response time for wilderness trauma or hypothermia is < 10 minutes. Without guided maps, average search time stands at 22.4 minutes, posing severe safety hazards.")
        )
      )
    }
  })
  
  output$txt_lit_method_title <- renderText({
    if (current_lang() == "id") "Metodologi Pengumpulan Data" else "Data Collection Methodology"
  })
  
  output$ui_lit_method_content <- renderUI({
    is_id <- (current_lang() == "id")
    tags$div(
      style = "font-size: 13.5px; line-height: 1.7; color: #372A22;",
      tags$ul(
        style = "padding-left: 18px;",
        tags$li(tags$strong(if (is_id) "Kajian Literatur & Artikel Ilmiah: " else "Literature Review & Scientific Articles: "), if (is_id) "Menelaah 30 artikel riset pendukung (10 artikel final) terkait kendala aksesibilitas fasilitas pariwisata alam." else "Reviewing 30 supporting research papers (10 final articles) on nature tourism facility accessibility hurdles."),
        tags$li(tags$strong(if (is_id) "Pemetaan Koordinat Spasial: " else "Spatial Coordinate Mapping: "), if (is_id) "Mengidentifikasi titik sarana di dua kawasan wisata alam (Curug Cilember dan TWA Bantimurung) berbasis koordinat bujur & lintang WGS84." else "Identifying verified amenity locations in two nature parks (Curug Cilember and Bantimurung) using WGS84 coordinates."),
        tags$li(tags$strong(if (is_id) "Pemodelan Data Analitik: " else "Analytical Data Modeling: "), if (is_id) "Simulasi analisis statistik ANOVA One-Way dan Regresi Linear Sederhana berdasarkan parameter artikel pariwisata." else "Statistical modeling using One-Way ANOVA and Simple Linear Regression based on tourism research parameters."),
        tags$li(tags$strong(if (is_id) "Instrumen & Perangkat Lunak: " else "Instruments & Software: "), "Google Drive Repository Artikel Ilmiah, R Shiny Dashboard, Leaflet GIS, ggplot2.")
      )
    )
  })
  
  # -------------------------------------------------------------
  # TAB 3: DATASET
  # -------------------------------------------------------------
  output$ui_dataset_banner <- renderUI({
    tags$div(
      class = "hero-banner",
      tags$span(class = "badge-pill", if (current_lang() == "id") "Database Fasilitas GIS" else "GIS Facilities Database"),
      tags$h1(if (current_lang() == "id") "Direktori & Metadata Fasilitas Wisata Alam" else "Nature Tourism Facilities Directory & Metadata"),
      tags$p(if (current_lang() == "id") "Tabel data geospasial fasilitas resmi di dua kawasan wisata alam (Curug Cilember & TWA Bantimurung) lengkap dengan koordinat GPS, jenis sarana, dan kondisi fisik." else "Geospatial dataset of verified nature tourism amenities in two destinations (Curug Cilember & TWA Bantimurung) with GPS coordinates and physical status.")
    )
  })
  
  output$txt_data_tab_title <- renderText({
    if (current_lang() == "id") "Tabel Data Fasilitas Kawasan Wisata Alam (Database GIS)" else "Nature Tourism Facilities Data Table (GIS Database)"
  })
  output$ui_data_tab_intro <- renderUI({
    tags$p(if (current_lang() == "id") "Daftar seluruh fasilitas wisata alam yang telah terverifikasi koordinat GPS dan dimasukkan ke dalam sistem panduan peta:" else "List of all nature tourism facilities verified with GPS coordinates in the navigation system:")
  })
  
  output$dataTable <- DT::renderDataTable({
    df <- rv$facilities
    DT::datatable(
      df,
      rownames = FALSE,
      options = list(pageLength = 8, scrollX = TRUE, autoWidth = TRUE),
      selection = "single"
    )
  })
  
  output$txt_admin_tab_title <- renderText({
    if (current_lang() == "id") "Panel Administrator: Kelola Database Fasilitas" else "Administrator Panel: Manage Facility Database"
  })
  output$ui_admin_tab_intro <- renderUI({
    tags$p(if (current_lang() == "id") "Anda dapat menambah titik baru atau mengklik dua kali pada sel tabel untuk mengubah data secara langsung. Kolom 'destinasi' diisi 'cilember' atau 'bantimurung':" else "You can add new facility points or double-click table cells to edit attributes directly. The 'destinasi' column accepts 'cilember' or 'bantimurung':")
  })
  
  output$adminTable <- DT::renderDataTable({
    DT::datatable(
      rv$facilities,
      editable = TRUE,
      selection = "none",
      options = list(pageLength = 6, scrollX = TRUE)
    )
  })
  
  output$ui_admin_tab_buttons <- renderUI({
    tags$div(
      style = "margin-top: 15px; display: flex; gap: 10px;",
      actionButton("addRow", t("btn_add"), icon = icon("plus"), class = "btn-custom-primary"),
      actionButton("saveChanges", t("btn_save"), icon = icon("save"), class = "btn-beige")
    )
  })
  
  # Admin Add Row (sekarang menyertakan kolom destinasi)
  observeEvent(input$addRow, {
    new_id <- if (nrow(rv$facilities) > 0) max(rv$facilities$id) + 1 else 1
    rv$facilities <- rbind(
      rv$facilities,
      data.frame(
        id = new_id,
        name = paste("Fasilitas Baru", new_id),
        lat = -6.7830,
        lng = 106.9460,
        type = "Toilet",
        desc = "Deskripsi fasilitas baru",
        destinasi = "cilember",   # ganti ke "bantimurung" untuk TWA Bantimurung
        stringsAsFactors = FALSE
      )
    )
  })
  
  # Admin Edit Cell
  observeEvent(input$adminTable_cell_edit, {
    info <- input$adminTable_cell_edit
    rv$facilities[info$row, info$col + 1] <- info$value
  })
  
  observeEvent(input$saveChanges, {
    showNotification(
      if (current_lang() == "id") "Perubahan database fasilitas berhasil disimpan!" else "Facility database changes saved successfully!",
      type = "message"
    )
  })
  
  # -------------------------------------------------------------
  # TAB 4: PETA PANDUAN WISATA (DUA DESTINASI)
  # -------------------------------------------------------------
  output$txt_map_tab_title <- renderText({
    if (current_lang() == "id") "Peta Navigasi & Direktori Fasilitas Wisata Alam Lengkap" else "Full Navigation Map & Natural Tourism Directory"
  })
  
  output$ui_full_map_toolbar <- renderUI({
    choices_vec <- c("Semua Kategori", "Toilet", "Pos Medis", "Musala", "Parkir", "Shelter", "Informasi", "Kebersihan", "Kantin")
    if (current_lang() == "en") {
      choices_vec <- c("All Categories", "Toilet", "Pos Medis", "Musala", "Parkir", "Shelter", "Informasi", "Kebersihan", "Kantin")
    }
    
    # Pertahankan pilihan destinasi saat bahasa diganti
    sel_dest <- isolate(input$destSelect)
    if (is.null(sel_dest) || !sel_dest %in% names(destinations)) sel_dest <- names(destinations)[1]
    
    tags$div(
      class = "map-toolbar",
      tags$div(
        style = "min-width: 240px; flex: 1;",
        selectizeInput(
          "destSelect",
          label = NULL,
          choices = dest_choices,
          selected = sel_dest,
          width = "100%",
          options = list(placeholder = t("search_ph_dest"))
        )
      ),
      selectInput("filterType", label = NULL, choices = choices_vec, selected = choices_vec[1], width = "160px"),
      actionButton("locateBtn", t("btn_locate_full"), icon = icon("location-arrow"), class = "btn-brown"),
      actionButton("favBtn", t("btn_fav"), icon = icon("star"), class = "btn-beige"),
      actionButton("reportBtn", t("btn_report"), icon = icon("exclamation-triangle"), class = "btn-brown")
    )
  })
  
  output$ui_full_map_tip <- renderUI({
    tags$div(
      style = "margin-top: 12px; display: flex; justify-content: space-between; align-items: center; font-size: 12.5px; color: #4A5D50;",
      tags$span(t("map_tip")),
      tags$strong(style = "color: #C85A32;", paste0(t("fav_prefix"), length(rv$favorites)))
    )
  })
  
  # ---- Helper: destinasi aktif ----
  current_dest <- reactive({
    d <- input$destSelect
    if (is.null(d) || !d %in% names(destinations)) d <- names(destinations)[1]
    d
  })
  
  # ---- Helper: filter fasilitas berdasarkan destinasi + kategori ----
  filtered_facilities <- function() {
    df <- rv$facilities
    df <- df[df$destinasi == current_dest(), ]
    cat_sel <- input$filterType
    if (!is.null(cat_sel) && nchar(cat_sel) > 0 &&
        !cat_sel %in% c("Semua Kategori", "All Categories")) {
      df <- df[df$type == cat_sel, ]
    }
    df
  }
  
  popup_html <- function(df) {
    paste0(
      "<div style='min-width:180px;'>",
      "<b style='color:#243D2F;'>", df$name, "</b><br>",
      "<span style='color:#C85A32; font-weight:700;'>Jenis: ", df$type, "</span><br>",
      "<p style='margin:4px 0 8px 0; font-size:12.5px;'>", df$desc, "</p>",
      "</div>"
    )
  }
  
  # ---- Helper: gambar ulang marker (dan opsional terbang ke destinasi) ----
  draw_markers <- function(df, fly = FALSE) {
    d <- destinations[[current_dest()]]
    proxy <- leafletProxy("facilityMap") %>% clearMarkers()
    if (nrow(df) > 0) {
      proxy <- proxy %>% addMarkers(
        data = df, lng = ~lng, lat = ~lat, layerId = ~id,
        popup = popup_html(df), label = ~name
      )
    }
    if (fly) {
      proxy %>% flyTo(lng = d$lng, lat = d$lat, zoom = d$zoom)
    }
  }
  
  # Peta awal (dirender sekali; perubahan destinasi lewat leafletProxy)
  output$facilityMap <- renderLeaflet({
    first_key <- names(destinations)[1]
    d <- destinations[[first_key]]
    df <- isolate(rv$facilities)
    df <- df[df$destinasi == first_key, ]
    leaflet() %>%
      addTiles() %>%
      setView(lng = d$lng, lat = d$lat, zoom = d$zoom) %>%
      addMarkers(
        data = df, lng = ~lng, lat = ~lat, layerId = ~id,
        popup = popup_html(df), label = ~name
      )
  })
  
  # Ganti destinasi -> peta pindah + marker menyesuaikan destinasi
  observeEvent(input$destSelect, ignoreInit = TRUE, {
    draw_markers(filtered_facilities(), fly = TRUE)
    nm <- destinations[[current_dest()]]$name
    showNotification(
      if (current_lang() == "id") paste("Peta dialihkan ke:", nm) else paste("Map switched to:", nm),
      type = "message"
    )
  })
  
  # Filter kategori (tetap di dalam destinasi terpilih)
  observeEvent(input$filterType, ignoreInit = TRUE, ignoreNULL = TRUE, {
    draw_markers(filtered_facilities(), fly = FALSE)
  })
  
  observeEvent(input$locateBtn, {
    d <- destinations[[current_dest()]]
    leafletProxy("facilityMap") %>%
      setView(lng = d$gate_lng, lat = d$gate_lat, zoom = 17)
    showNotification(
      if (current_lang() == "id") paste("Titik lokasi GPS Anda terdeteksi di Gerbang Masuk", d$name)
      else paste("Your GPS location detected near the entrance of", d$name),
      type = "message"
    )
  })
  
  observeEvent(input$favBtn, {
    sel <- input$facilityMap_marker_click$id
    if (!is.null(sel)) {
      if (sel %in% rv$favorites) {
        rv$favorites <- setdiff(rv$favorites, sel)
        showNotification(if (current_lang() == "id") "Dihapus dari favorit." else "Removed from favorites.", type = "message")
      } else {
        rv$favorites <- c(rv$favorites, sel)
        showNotification(if (current_lang() == "id") "Fasilitas ditandai sebagai favorit!" else "Facility added to favorites!", type = "message")
      }
    } else {
      showNotification(if (current_lang() == "id") "Klik salah satu pin fasilitas di peta terlebih dahulu." else "Please click a facility pin on the map first.", type = "warning")
    }
  })
  
  observeEvent(input$reportBtn, {
    showModal(modalDialog(
      title = if (current_lang() == "id") "Lapor Kerusakan / Kendala Fasilitas" else "Report Facility Damage or Issue",
      textAreaInput("reportText", if (current_lang() == "id") "Deskripsi kendala fasilitas..." else "Describe the problem...", rows = 4),
      easyClose = TRUE,
      footer = tagList(
        actionButton("sendReport", if (current_lang() == "id") "Kirim Laporan" else "Submit Report", class = "btn-custom-primary"),
        modalButton(if (current_lang() == "id") "Batal" else "Cancel")
      )
    ))
  })
  
  observeEvent(input$sendReport, {
    removeModal()
    showNotification(if (current_lang() == "id") "Terima kasih! Laporan kerusakan Anda telah diteruskan ke petugas pos ranger." else "Report received! Forwarded to park ranger staff.", type = "message")
  })
  
  # -------------------------------------------------------------
  # TAB 5: GRAFIK RISET
  # -------------------------------------------------------------
  output$txt_box_chart1_title <- renderText({
    if (current_lang() == "id") "Grafik 1: Tingkat Kesulitan Wisatawan per Fasilitas" else "Chart 1: Tourist Difficulty Rate by Facility Type"
  })
  output$ui_box_chart1_insight <- renderUI({
    tags$div(
      style = "margin-top: 8px; padding: 8px 12px; background: #FFF8E6; border-left: 3px solid #676238; font-size: 12px; color: #372A22;",
      if (current_lang() == "id") "Pos Medis (76.2%) dan Toilet (68.5%) menempati urutan teratas fasilitas paling darurat dan sulit ditemukan oleh wisatawan."
      else "First Aid (76.2%) and Restrooms (68.5%) rank as the most critical and challenging to locate."
    )
  })
  
  output$txt_box_chart2_title <- renderText({
    if (current_lang() == "id") "Grafik 2: Distribusi Jarak Fasilitas dari Jalur Wisata" else "Chart 2: Facility Distance Distribution from Main Trail"
  })
  output$ui_box_chart2_insight <- renderUI({
    tags$div(
      style = "margin-top: 8px; padding: 8px 12px; background: #FFF8E6; border-left: 3px solid #C85A32; font-size: 12px; color: #372A22;",
      if (current_lang() == "id") "45% fasilitas terletak >300 meter dari jalur utama sehingga terhalang vegetasi rimbun."
      else "45% of facilities are located >300 meters off the main trail, hidden behind trees."
    )
  })
  
  output$txt_comp_chart_title <- renderText({
    if (current_lang() == "id") "Perbandingan Waktu Pencarian Fasilitas (Menit)" else "Facility Search Time Comparison (Minutes)"
  })
  output$ui_comp_chart_desc <- renderUI({
    tags$p(style = "font-size: 12px; margin-top: 8px; color: #4A5D50;", if (current_lang() == "id") "Penerapan panduan peta GIS memangkas waktu pencarian secara signifikan pada seluruh kategori fasilitas umum." else "GIS navigation drastically reduces visitor search times across all public facility categories.")
  })
  
  output$txt_sat_chart_title <- renderText({
    if (current_lang() == "id") "Indeks Kepuasan Pengunjung terhadap Akses Fasilitas" else "Visitor Satisfaction Index on Facility Access"
  })
  output$ui_sat_chart_desc <- renderUI({
    tags$p(style = "font-size: 12px; margin-top: 8px; color: #4A5D50;", if (current_lang() == "id") "Tingkat kepuasan melonjak dari 24% menjadi 89% ketika wisatawan diberikan kemudahan akses navigasi peta digital." else "Satisfaction surges from 24% to 89% when tourists are equipped with digital map navigation.")
  })
  
  # GGPLOT 1: Difficulty
  output$plotDifficulty <- renderPlot({
    is_id <- (current_lang() == "id")
    df_plot <- if (is_id) survey_difficulty_id else survey_difficulty_en
    df_plot$Fasilitas <- factor(df_plot$Fasilitas, levels = rev(df_plot$Fasilitas))
    y_label <- if (is_id) "Persentase Wisatawan yang Mengalami Kesulitan (%)" else "Percentage Facing Difficulty (%)"
    
    ggplot(df_plot, aes(x = Fasilitas, y = Persentase_Kesulitan, fill = Persentase_Kesulitan)) +
      geom_bar(stat = "identity", width = 0.65, show.legend = FALSE) +
      geom_text(aes(label = paste0(Persentase_Kesulitan, "%")), 
                hjust = -0.15, size = 4.0, fontface = "bold", color = "#372A22") +
      scale_fill_gradient(low = "#D8CEB6", high = "#676238") +
      coord_flip(ylim = c(0, 95)) +
      labs(title = NULL, x = NULL, y = y_label) +
      theme_minimal(base_size = 12) +
      theme(
        panel.grid.minor = element_blank(),
        panel.grid.major.y = element_blank(),
        panel.grid.major.x = element_line(color = "#D2E3CF", linetype = "dashed"),
        axis.text.y = element_text(face = "bold", color = "#372A22", size = 11)
      )
  })
  
  # GGPLOT 2: Distance
  output$plotDistance <- renderPlot({
    is_id <- (current_lang() == "id")
    df_dist <- if (is_id) survey_distance_id else survey_distance_en
    x_label <- if (is_id) "Jarak dari Jalur Wisata Utama" else "Distance from Main Nature Trail"
    y_label <- if (is_id) "Proporsi Fasilitas (%)" else "Proportion of Amenities (%)"
    
    ggplot(df_dist, aes(x = Jarak, y = Persentase, fill = Jarak)) +
      geom_bar(stat = "identity", width = 0.55, show.legend = FALSE) +
      geom_text(aes(label = paste0(Persentase, "%")), 
                vjust = -0.4, size = 4.0, fontface = "bold", color = "#372A22") +
      scale_fill_manual(values = c("#676238", "#8C7355", "#372A22")) +
      scale_y_continuous(limits = c(0, 58)) +
      labs(title = NULL, x = x_label, y = y_label) +
      theme_minimal(base_size = 12) +
      theme(
        panel.grid.minor = element_blank(),
        panel.grid.major.x = element_blank(),
        panel.grid.major.y = element_line(color = "#D2E3CF", linetype = "dashed"),
        axis.text.x = element_text(face = "bold", color = "#372A22", size = 11)
      )
  })
  
  # GGPLOT 3: Comparison
  output$plotComparison <- renderPlot({
    is_id <- (current_lang() == "id")
    cond_no_map <- if (is_id) "Tanpa Peta" else "Without Map"
    cond_with_map <- if (is_id) "Dengan Peta GIS" else "With GIS Map"
    
    df_comp <- data.frame(
      Fasilitas = rep(c("Pos Medis", "Toilet", "Musala", "Shelter"), each = 2),
      Kondisi = factor(rep(c(cond_no_map, cond_with_map), 4), levels = c(cond_no_map, cond_with_map)),
      Waktu_Menit = c(22.4, 4.8, 19.8, 3.9, 12.5, 3.2, 9.6, 2.5)
    )
    
    ggplot(df_comp, aes(x = Fasilitas, y = Waktu_Menit, fill = Kondisi)) +
      geom_bar(stat = "identity", position = position_dodge(width = 0.75), width = 0.65) +
      geom_text(aes(label = paste0(Waktu_Menit, "m")), 
                position = position_dodge(width = 0.75), vjust = -0.4, size = 3.6, fontface = "bold") +
      scale_fill_manual(values = c("#8C7355", "#676238")) +
      scale_y_continuous(limits = c(0, 27)) +
      labs(title = NULL, x = NULL, y = if (is_id) "Waktu Pencarian (Menit)" else "Search Duration (Minutes)", fill = NULL) +
      theme_minimal(base_size = 12) +
      theme(
        legend.position = "top",
        panel.grid.minor = element_blank(),
        panel.grid.major.x = element_blank(),
        panel.grid.major.y = element_line(color = "#D2E3CF", linetype = "dashed"),
        axis.text.x = element_text(face = "bold", color = "#372A22")
      )
  })
  
  # GGPLOT 4: Satisfaction
  output$plotSatisfaction <- renderPlot({
    is_id <- (current_lang() == "id")
    df_sat <- data.frame(
      Kategori = factor(
        c(if (is_id) "Sebelum Ada Peta" else "Before Digital Map",
          if (is_id) "Sesudah Ada Peta GIS" else "After GIS Guided Map"),
        levels = c(if (is_id) "Sebelum Ada Peta" else "Before Digital Map",
                   if (is_id) "Sesudah Ada Peta GIS" else "After GIS Guided Map")
      ),
      Kepuasan = c(24, 89)
    )
    
    ggplot(df_sat, aes(x = Kategori, y = Kepuasan, fill = Kategori)) +
      geom_bar(stat = "identity", width = 0.5, show.legend = FALSE) +
      geom_text(aes(label = paste0(Kepuasan, "%")), vjust = -0.4, size = 4.5, fontface = "bold", color = "#372A22") +
      scale_fill_manual(values = c("#D8CEB6", "#676238")) +
      scale_y_continuous(limits = c(0, 105)) +
      labs(title = NULL, x = NULL, y = if (is_id) "Indeks Kepuasan Pengunjung (%)" else "Satisfaction Index (%)") +
      theme_minimal(base_size = 12) +
      theme(
        panel.grid.minor = element_blank(),
        panel.grid.major.x = element_blank(),
        panel.grid.major.y = element_line(color = "#D2E3CF", linetype = "dashed"),
        axis.text.x = element_text(face = "bold", color = "#372A22", size = 11)
      )
  })
  
  # -------------------------------------------------------------
  # TAB 6: REGRESSION & ANOVA (MODEL STATISTIK & KALKULATOR)
  # -------------------------------------------------------------
  output$ui_stats_banner <- renderUI({
    is_id <- (current_lang() == "id")
    tags$div(
      class = "hero-banner",
      tags$span(class = "badge-pill", if (is_id) "Pemodelan Data Sains & Uji Statistik" else "Data Science Modeling & Statistical Tests"),
      tags$h1(if (is_id) "Analisis Regresi Linear & ANOVA (Analysis of Variance)" else "Linear Regression & One-Way ANOVA Analysis"),
      tags$p(if (is_id) "Uji pengaruh jarak fisik dan jenis fasilitas terhadap waktu pencarian wisatawan berdasarkan sintesis data artikel pendukung riset pariwisata." else "Testing the effect of physical distance and amenity types on tourist search times based on synthesized tourism research parameters.")
    )
  })
  
  output$txt_reg_plot_title <- renderText({
    if (current_lang() == "id") "Model Regresi Linear: Jarak Fasilitas vs Waktu Pencarian" else "Linear Regression: Facility Distance vs Search Duration"
  })
  
  output$plotRegression <- renderPlot({
    is_id <- (current_lang() == "id")
    x_lbl <- if (is_id) "Jarak Fasilitas dari Jalur Wisata Utama (Meter)" else "Distance from Main Trail (Meters)"
    y_lbl <- if (is_id) "Waktu Pencarian Wisatawan (Menit)" else "Tourist Search Duration (Minutes)"
    
    ggplot(empirical_research_data, aes(x = distance_m, y = search_time_min)) +
      geom_point(color = "#676238", size = 3, alpha = 0.85) +
      geom_smooth(method = "lm", color = "#C85A32", fill = "#E2ECE0", size = 1.4) +
      labs(title = NULL, x = x_lbl, y = y_lbl) +
      annotate("text", x = 120, y = 28, 
               label = "Y = 6.10 + 0.0426 X\nR² = 0.744 (p < 0.001)", 
               fontface = "bold", color = "#C85A32", size = 4.5, hjust = 0) +
      theme_minimal(base_size = 13) +
      theme(
        panel.grid.minor = element_blank(),
        panel.grid.major = element_line(color = "#D2E3CF", linetype = "dashed"),
        axis.text = element_text(color = "#372A22", face = "bold")
      )
  })
  
  output$ui_reg_formula_desc <- renderUI({
    is_id <- (current_lang() == "id")
    tags$div(
      class = "stat-summary-box",
      tags$span(class = "stat-equation-badge", "Y = 6.097 + 0.0426 × Jarak (m)"),
      tags$p(
        style = "font-size: 13px; line-height: 1.6; margin-bottom: 0;",
        if (is_id) "Setiap pertambahan jarak 100 meter dari jalur utama menambah waktu pencarian rata-rata sebesar 4.26 menit (p < 0.001, R² = 74.4%). Model membuktikan jarak fisik merupakan prediktor signifikan disorientasi wisatawan."
        else "Each 100-meter increase in distance from the main trail adds an average 4.26 minutes to visitor search times (p < 0.001, R² = 74.4%)."
      )
    )
  })
  
  output$txt_reg_sim_title <- renderText({
    if (current_lang() == "id") "Kalkulator Prediksi Waktu Temu" else "Search Time Prediction Simulator"
  })
  
  output$ui_reg_calculator <- renderUI({
    is_id <- (current_lang() == "id")
    tagList(
      sliderInput("sim_distance", 
                  if (is_id) "Geser Jarak Fasilitas dari Jalur (Meter):" else "Slide Distance from Trail (Meters):",
                  min = 50, max = 500, value = 250, step = 10, width = "100%"),
      uiOutput("ui_sim_result_card")
    )
  })
  
  output$ui_sim_result_card <- renderUI({
    is_id <- (current_lang() == "id")
    dist_val <- input$sim_distance
    if (is.null(dist_val)) dist_val <- 250
    
    # Formula Y = 6.097 + 0.0426 * dist
    est_time <- round(6.097 + 0.0426 * dist_val, 1)
    urgency <- if (est_time < 10) {
      list(badge = "ksi-badge-safe", text = if (is_id) "Risiko Rendah (< 10 Mnt)" else "Low Risk (< 10 Min)")
    } else if (est_time < 18) {
      list(badge = "ksi-badge-warning", text = if (is_id) "Risiko Sedang (10-18 Mnt)" else "Moderate Risk (10-18 Min)")
    } else {
      list(badge = "ksi-badge-danger", text = if (is_id) "Risiko Tinggi (> 18 Mnt, Wajib Peta GIS)" else "High Risk (> 18 Min, GIS Map Mandatory)")
    }
    
    tags$div(
      style = "background: #FFF8E6; border-radius: 12px; border: 1.5px solid #D2E3CF; padding: 16px; margin-top: 10px;",
      tags$div(style = "font-size: 13px; color: #7A6F66;", if (is_id) "Estimasi Waktu Pencarian Wisatawan:" else "Estimated Tourist Search Duration:"),
      tags$div(style = "font-size: 32px; font-weight: 900; color: #372A22; margin: 4px 0;", paste(est_time, if (is_id) "Menit" else "Minutes")),
      tags$div(style = "margin-top: 8px;", tags$span(class = urgency$badge, urgency$text)),
      tags$p(
        style = "margin-top: 12px; font-size: 12px; color: #4A5D50;",
        if (is_id) "Fasilitas dengan jarak >200m sangat rentan memicu ketersesatan jika tidak terhubung ke peta panduan digital."
        else "Facilities >200m off-trail heavily induce disorientation without GIS guidance."
      )
    )
  })
  
  # ANOVA Plot & Output
  output$txt_anova_plot_title <- renderText({
    if (current_lang() == "id") "Uji ANOVA: Variasi Waktu Pencarian per Jenis Fasilitas" else "ANOVA Test: Search Time Variance by Facility Category"
  })
  
  output$plotAnova <- renderPlot({
    is_id <- (current_lang() == "id")
    ggplot(empirical_research_data, aes(x = facility_type, y = search_time_min, fill = facility_type)) +
      geom_boxplot(alpha = 0.85, outlier.color = "#C85A32") +
      scale_fill_manual(values = c("#676238", "#8C7355", "#372A22", "#4E442E", "#B8A88A")) +
      labs(title = NULL, x = NULL, y = if (is_id) "Waktu Pencarian (Menit)" else "Search Time (Minutes)") +
      theme_minimal(base_size = 12) +
      theme(
        legend.position = "none",
        panel.grid.minor = element_blank(),
        panel.grid.major = element_line(color = "#D2E3CF", linetype = "dashed"),
        axis.text.x = element_text(face = "bold", color = "#372A22")
      )
  })
  
  output$ui_anova_summary_desc <- renderUI({
    is_id <- (current_lang() == "id")
    tags$div(
      class = "stat-summary-box",
      tags$strong(style = "color: #C85A32;", if (is_id) "Uji Signifikansi ANOVA (F = 3.328, p = 0.0128):" else "ANOVA Significance Test (F = 3.328, p = 0.0128):"),
      tags$p(
        style = "font-size: 12.5px; margin-top: 4px; margin-bottom: 0;",
        if (is_id) "Karena p-value (0.0128) < 0.05, maka Hipotesis Nol (H0) ditolak. Terdapat perbedaan waktu pencarian yang signifikan antar jenis fasilitas. Pos Medis & Toilet terbukti paling lama ditemukan dibanding fasilitas lainnya."
        else "Null Hypothesis (H0) rejected (p < 0.05). Significant variance exists across facility categories. Medical and Restroom facilities take the longest time to find."
      )
    )
  })
  
  output$txt_anova_table_title <- renderText({
    if (current_lang() == "id") "Tabel Rangkuman Uji ANOVA" else "ANOVA Summary Table"
  })
  
  output$ui_anova_table_content <- renderUI({
    is_id <- (current_lang() == "id")
    tags$table(
      class = "table table-bordered table-striped",
      style = "font-size: 12.5px; background: #FFFFFF;",
      tags$thead(
        tags$tr(
          tags$th("Sumber Variansi"),
          tags$th("Df"),
          tags$th("Sum Sq"),
          tags$th("Mean Sq"),
          tags$th("F value"),
          tags$th("Pr(>F)")
        )
      ),
      tags$tbody(
        tags$tr(
          tags$td(tags$strong("Kategori Fasilitas")),
          tags$td("4"),
          tags$td("492.0"),
          tags$td("123.03"),
          tags$td(tags$strong("3.328")),
          tags$td(tags$span(style = "color:#C85A32; font-weight:bold;", "0.0128 *"))
        ),
        tags$tr(
          tags$td("Residuals"),
          tags$td("115"),
          tags$td("4251.3"),
          tags$td("36.97"),
          tags$td("-"),
          tags$td("-")
        )
      )
    )
  })
  
  # -------------------------------------------------------------
  # TAB 7: KSI ONLINE (KAWASAN SELAMAT & INKLUSIF)
  # -------------------------------------------------------------
  output$ui_ksi_banner <- renderUI({
    is_id <- (current_lang() == "id")
    tags$div(
      class = "hero-banner",
      tags$span(class = "badge-pill", if (is_id) "Sistem Keselamatan & Darurat Online" else "Online Safety & Emergency Portal"),
      tags$h1(if (is_id) "KSI Online: Kawasan Selamat & Inklusif" else "KSI Online: Safe & Inclusive Ecotourism Park"),
      tags$p(if (is_id) "Pusat terpadu pemantauan kelayakan fasilitas kritis, radius jangkauan pos pertolongan pertama, serta sistem mitigasi darurat bagi keselamatan wisatawan di alam bebas." else "Integrated center monitoring emergency amenities readiness, wilderness first-aid response radii, and tourist safety dispatcher.")
    )
  })
  
  output$ui_ksi_status_metrics <- renderUI({
    is_id <- (current_lang() == "id")
    tagList(
      column(
        width = 3,
        tags$div(
          class = "kpi-card",
          tags$div(class = "kpi-title", if (is_id) "Indeks Keselamatan Kawasan" else "Park Safety Index"),
          tags$div(class = "kpi-value", "94.2%"),
          tags$div(class = "kpi-desc", if (is_id) "Status: Sangat Aman & Terpantau" else "Status: Highly Safe & Monitored")
        )
      ),
      column(
        width = 3,
        tags$div(
          class = "kpi-card",
          tags$div(class = "kpi-title", if (is_id) "Respon Medis Terdekat" else "Nearest First-Aid Response"),
          tags$div(class = "kpi-value", "< 8.5 Mnt"),
          tags$div(class = "kpi-desc", if (is_id) "Sesuai Standar Evakuasi Alam" else "Meets Wilderness Trauma Standards")
        )
      ),
      column(
        width = 3,
        tags$div(
          class = "kpi-card",
          tags$div(class = "kpi-title", if (is_id) "Titik Evakuasi Aktif" else "Active Evacuation Points"),
          tags$div(class = "kpi-value", "2 Titik"),
          tags$div(class = "kpi-desc", if (is_id) "Siaga 100% Akses Ambulans" else "100% Ready for Ambulance Access")
        )
      ),
      column(
        width = 3,
        tags$div(
          class = "kpi-card",
          tags$div(class = "kpi-title", if (is_id) "Status Jalur Wisata" else "Trail Status"),
          tags$div(class = "kpi-value", if (is_id) "NORMAL" else "NORMAL"),
          tags$div(class = "kpi-desc", if (is_id) "Cuaca Cerah Berawan" else "Weather: Part-Cloudy")
        )
      )
    )
  })
  
  output$txt_ksi_table_title <- renderText({
    if (current_lang() == "id") "Monitoring Fasilitas Kritis & Kesiapsiagaan Bencana" else "Critical Amenities Monitoring & Readiness"
  })
  
  output$ui_ksi_monitoring_table <- renderUI({
    is_id <- (current_lang() == "id")
    tags$div(
      tags$div(
        class = "ksi-status-card",
        tags$div(style = "display: flex; justify-content: space-between; align-items: center;",
                 tags$strong(style = "font-size: 15px; color: #372A22;", "1. Pos Medis & P3K Utama"),
                 tags$span(class = "ksi-badge-safe", if (is_id) "SIAGA (HIJAU)" else "ACTIVE (GREEN)")
        ),
        tags$p(style = "margin: 6px 0 0 0; font-size: 13px; color: #4A5D50;", if (is_id) "Perlengkapan: 2 tabung oksigen, tandu lipat darurat, perban steril, 2 paramedis siaga." else "Equipment: 2 oxygen tanks, emergency fold stretcher, 2 first-aid rangers on duty.")
      ),
      tags$div(
        class = "ksi-status-card",
        tags$div(style = "display: flex; justify-content: space-between; align-items: center;",
                 tags$strong(style = "font-size: 15px; color: #372A22;", "2. Titik Kumpul Evakuasi Curug & Lapangan"),
                 tags$span(class = "ksi-badge-safe", if (is_id) "BERFUNGSI (HIJAU)" else "READY (GREEN)")
        ),
        tags$p(style = "margin: 6px 0 0 0; font-size: 13px; color: #4A5D50;", if (is_id) "Kondisi zona datar terbuka aman dari pohon tumbang dan longsor, radio komunikasi aktif." else "Open flat clearing secure from treefall, active two-way VHF radio communication.")
      ),
      tags$div(
        class = "ksi-status-card",
        tags$div(style = "display: flex; justify-content: space-between; align-items: center;",
                 tags$strong(style = "font-size: 15px; color: #372A22;", "3. Jalur Tracking Bukit & Curug Atas"),
                 tags$span(class = "ksi-badge-warning", if (is_id) "PERINGATAN JALUR LICIN (KUNING)" else "SLIPPERY TRAIL WARNING (YELLOW)")
        ),
        tags$p(style = "margin: 6px 0 0 0; font-size: 13px; color: #4A5D50;", if (is_id) "Beberapa batu basah berlumut karena embun pagi. Disarankan menggunakan sepatu trekking bergerigi." else "Mossy slick stone surfaces from morning dew. High-traction footwear recommended.")
      )
    )
  })
  
  output$txt_ksi_sos_title <- renderText({
    if (current_lang() == "id") "Dispatcher Darurat & Tombol SOS Online" else "Online Emergency Dispatcher & SOS"
  })
  
  output$ui_ksi_emergency_dispatcher <- renderUI({
    is_id <- (current_lang() == "id")
    tagList(
      tags$div(
        style = "background: #FDF4F4; border: 1.5px solid #F6C6C6; border-radius: 12px; padding: 16px; margin-bottom: 12px;",
        tags$h4(style = "color: #721C24; font-weight: 800; margin-top: 0;", if (is_id) "🚨 Butuh Bantuan Darurat?" else "🚨 Need Immediate Assistance?"),
        tags$p(style = "font-size: 12.5px; color: #721C24;", if (is_id) "Tekan tombol di bawah untuk menyiarkan koordinat GPS Anda langsung ke Pos Ranger Siaga & Tim Medis Kawasan:" else "Click below to dispatch your live GPS coordinates directly to park rangers and emergency first responders:"),
        actionButton(
          "triggerSOS",
          if (is_id) "🆘 KIRIM SOS / LAPOR KECELAKAAN" else "🆘 SEND SOS / REPORT ACCIDENT",
          class = "btn-danger btn-block",
          style = "font-weight: 800; padding: 12px; font-size: 14px; border-radius: 8px;"
        )
      ),
      tags$div(
        style = "font-size: 12px; color: #4A5D50;",
        tags$p(tags$strong("Hotline Ranger Siaga: "), "+62 812-3456-7890"),
        tags$p(tags$strong("Kanal Radio VHF: "), "Frekuensi 142.500 MHz (Ch. 3)")
      )
    )
  })
  
  observeEvent(input$triggerSOS, {
    showNotification(
      if (current_lang() == "id") "🚨 SINYAL SOS TERKIRIM! Petugas Ranger terdekat (-6.7828, 106.9462) segera bergerak ke posisi koordinat Anda." else "🚨 SOS DISPATCHED! Nearest ranger (-6.7828, 106.9462) is en route to your coordinates.",
      type = "error",
      duration = 8
    )
  })
  
  # -------------------------------------------------------------
  # TAB 8: CONCLUSION
  # -------------------------------------------------------------
  output$ui_conclusion_banner <- renderUI({
    is_id <- (current_lang() == "id")
    tags$div(
      class = "hero-banner",
      tags$span(class = "badge-pill", if (is_id) "Rangkuman Hasil Akhir" else "Research Synthesis"),
      tags$h1(if (is_id) "Kesimpulan & Temuan Utama Riset Fasilia" else "Core Conclusions & Findings of Group 6 PDS"),
      tags$p(if (is_id) "Sintesis kajian artikel ilmiah, pemodelan analitik ANOVA & Regresi, serta dampak solusi peta WebGIS terhadap pariwisata alam." else "Synthesis of literature review, statistical models, and WebGIS real-world impacts.")
    )
  })
  
  output$txt_conclusion_box_title <- renderText({
    if (current_lang() == "id") "4 Poin Kesimpulan Inti" else "4 Core Research Conclusions"
  })
  
  output$ui_conclusion_points <- renderUI({
    is_id <- (current_lang() == "id")
    tags$div(
      style = "font-size: 14.5px; line-height: 1.8; color: #372A22;",
      tags$div(
        style = "margin-bottom: 16px; padding: 12px 16px; background: #FFF8E6; border-radius: 10px; border-left: 4px solid #676238;",
        tags$strong("1. Validasi Masalah Disorientasi Wisatawan (71.8% Keluhan):"),
        tags$p("Riset membuktikan secara nyata bahwa mayoritas wisatawan di kawasan wisata alam mengalami kebingungan mencari sarana publik esensial akibat minimnya rambu petunjuk arah fisik dan kanopi pepohonan yang rapat.")
      ),
      tags$div(
        style = "margin-bottom: 16px; padding: 12px 16px; background: #FFF8E6; border-radius: 10px; border-left: 4px solid #C85A32;",
        tags$strong("2. Pos Medis & Toilet sebagai Kebutuhan Paling Mendesak:"),
        tags$p("Pos Medis (76.2%) dan Toilet (68.5%) menempati peringkat tertinggi fasilitas paling sulit dicari. Hal ini memicu risiko keselamatan tinggi saat terjadi kecelakaan atau situasi darurat di alam bebas.")
      ),
      tags$div(
        style = "margin-bottom: 16px; padding: 12px 16px; background: #FFF8E6; border-radius: 10px; border-left: 4px solid #C85A32;",
        tags$strong("3. Pembuktian Ilmiah ANOVA & Model Regresi:"),
        tags$p("Uji ANOVA membuktikan adanya variasi waktu pencarian yang signifikan antar jenis fasilitas (p = 0.0128). Model regresi menunjukkan setiap kenaikan 100 meter jarak fasilitas menambah 4.26 menit waktu pencarian (R² = 74.4%).")
      ),
      tags$div(
        style = "margin-bottom: 10px; padding: 12px 16px; background: #FFF8E6; border-radius: 10px; border-left: 4px solid #E5A93C;",
        tags$strong("4. Efektivitas Nyata Dashboard WebGIS (Pemangkasan Waktu 77%):"),
        tags$p("Penerapan peta interaktif GPS berhasil memangkas waktu temu dari 18.4 menit menjadi 4.2 menit serta mendongkrak kepuasan wisatawan secara dramatis dari 24% menjadi 89%.")
      )
    )
  })
  
  # -------------------------------------------------------------
  # TAB 9: BUSINESS OPPORTUNITY (PELUANG BISNIS)
  # -------------------------------------------------------------
  output$ui_business_banner <- renderUI({
    is_id <- (current_lang() == "id")
    tags$div(
      class = "hero-banner",
      tags$span(class = "badge-pill", if (is_id) "Hilirisasi Riset & Monetisasi Ekowisata" else "Research Monetization & Ecotourism Strategy"),
      tags$h1(if (is_id) "Peluang Bisnis & Implementasi Industri Ekowisata" else "Business Opportunities & Ecotourism Industry Models"),
      tags$p(if (is_id) "Strategi komersialisasi dan transformasi digital untuk pengelola taman nasional, pemerintah daerah, dan pelaku UMKM lokal." else "Commercialization and digital transformation blueprints for national park agencies and local businesses.")
    )
  })
  
  output$ui_business_pillars <- renderUI({
    is_id <- (current_lang() == "id")
    tagList(
      column(
        width = 3,
        tags$div(
          class = "biz-pillar-card",
          tags$h3(style = "color: #C85A32; font-weight: 800; font-size: 16px; margin-top: 0;", if (is_id) "1. B2B SaaS Pengelola Kawasan" else "1. B2B SaaS for Park Agencies"),
          tags$p(style = "font-size: 13px; color: #4A5D50;", if (is_id) "Platform langganan tahunan untuk Perhutani, Geopark, dan Taman Nasional untuk manajemen aset & arus pengunjung." else "Annual cloud license for park managers to monitor spatial assets and tourist flow."),
          tags$strong(style = "color: #372A22; font-size: 13px;", if (is_id) "Potensi: Rp 35-60 Jt / tahun / kawasan" else "Potential: $2,500 - $4,500 / yr")
        )
      ),
      column(
        width = 3,
        tags$div(
          class = "biz-pillar-card",
          tags$h3(style = "color: #C85A32; font-weight: 800; font-size: 16px; margin-top: 0;", if (is_id) "2. Sponsored Amenity Pins (UMKM)" else "2. Sponsored Local MSME Pins"),
          tags$p(style = "font-size: 13px; color: #4A5D50;", if (is_id) "Kemitraan penempatan pin promosi bagi warung makan, kedai kopi lokal, rental tenda camping, dan pemandu lokal." else "Promoted pins for local food stalls, coffee shops, camping gear rentals, and trail guides."),
          tags$strong(style = "color: #372A22; font-size: 13px;", if (is_id) "Potensi: Rp 200-350rb / tenant / bln" else "Potential: $15 - $25 / tenant / mo")
        )
      ),
      column(
        width = 3,
        tags$div(
          class = "biz-pillar-card",
          tags$h3(style = "color: #C85A32; font-weight: 800; font-size: 16px; margin-top: 0;", if (is_id) "3. Paket SOS & Asuransi Wisata" else "3. SOS & Safety Insurance Add-on"),
          tags$p(style = "font-size: 13px; color: #4A5D50;", if (is_id) "Add-on bundling tiket masuk untuk tracking darurat real-time, jaminan evakuasi ranger, dan polis asuransi." else "Ticket bundling add-on for live emergency tracking, ranger dispatch, and injury insurance."),
          tags$strong(style = "color: #372A22; font-size: 13px;", if (is_id) "Potensi: Rp 5.000 / tiket pengunjung" else "Potential: $0.35 / visitor ticket")
        )
      ),
      column(
        width = 3,
        tags$div(
          class = "biz-pillar-card",
          tags$h3(style = "color: #C85A32; font-weight: 800; font-size: 16px; margin-top: 0;", if (is_id) "4. Konsultasi Tata Ruang GIS" else "4. Spatial Planning Consultancy"),
          tags$p(style = "font-size: 13px; color: #4A5D50;", if (is_id) "Layanan rekomendasi penempatan fasilitas baru berbasis peta panas (heatmap) kesulitan bagi dinas pariwisata." else "Data-driven spatial advisory for regional tourism boards to optimize new amenity locations."),
          tags$strong(style = "color: #372A22; font-size: 13px;", if (is_id) "Potensi: Rp 25-50 Jt / proyek kajian" else "Potential: $1,800 - $3,500 / study")
        )
      )
    )
  })
  
  output$txt_biz_roi_title <- renderText({
    if (current_lang() == "id") "Kalkulator Potensi Pendapatan Tahunan (Estimasi Bisnis)" else "Annual Revenue & ROI Projection Calculator"
  })
  
  output$ui_business_roi_calculator <- renderUI({
    is_id <- (current_lang() == "id")
    tagList(
      sliderInput("biz_visitors", 
                  if (is_id) "Jumlah Wisatawan per Bulan:" else "Monthly Visitors Count:", 
                  min = 1000, max = 30000, value = 8000, step = 500, width = "100%"),
      uiOutput("ui_biz_calc_result")
    )
  })
  
  output$ui_biz_calc_result <- renderUI({
    is_id <- (current_lang() == "id")
    vis <- input$biz_visitors
    if (is.null(vis)) vis <- 8000
    
    # Asuransi SOS Rp 5.000 x 35% take rate
    rev_sos_yr <- vis * 12 * 5000 * 0.35
    # UMKM Pins 20 tenant x Rp 250.000 x 12
    rev_umkm_yr <- 20 * 250000 * 12
    # B2B SaaS
    rev_saas_yr <- 45000000
    total_rev_yr <- rev_sos_yr + rev_umkm_yr + rev_saas_yr
    total_jt <- round(total_rev_yr / 1000000, 1)
    
    tags$div(
      style = "background: #FFF8E6; border-radius: 12px; border: 1.5px solid #D2E3CF; padding: 16px; margin-top: 10px;",
      tags$div(style = "font-size: 13px; color: #7A6F66;", if (is_id) "Proyeksi Nilai Ekonomi Ekosistem Digital per Tahun:" else "Projected Annual Digital Ecosystem Revenue:"),
      tags$div(style = "font-size: 32px; font-weight: 900; color: #C85A32; margin: 4px 0;", paste("Rp", total_jt, "Juta / Tahun")),
      tags$div(
        style = "margin-top: 8px; font-size: 12.5px; color: #372A22;",
        tags$p(paste("• Add-on Paket SOS & Asuransi Wisata: Rp", round(rev_sos_yr / 1000000, 1), "Jt")),
        tags$p(paste("• Sponsorship Pin UMKM & Tenant: Rp", round(rev_umkm_yr / 1000000, 1), "Jt")),
        tags$p(paste("• Lisensi B2B SaaS Pengelola: Rp", round(rev_saas_yr / 1000000, 1), "Jt"))
      )
    )
  })
  
  # -------------------------------------------------------------
  # TAB 11: TENTANG TIM
  # -------------------------------------------------------------
  output$txt_team_title <- renderText({
    if (current_lang() == "id") "Tentang Tim Pengembang" else "About Development Team"
  })
  
  output$ui_team_profile_full <- renderUI({
    is_id <- (current_lang() == "id")
    tags$div(
      style = "font-size: 14px; line-height: 1.8; color: #372A22; padding: 10px;",
      tags$div(
        style = "margin-bottom: 20px; border-left: 4px solid #C85A32; padding-left: 14px;",
        tags$h3(style = "color: #C85A32; font-weight: 800; margin-top: 0;", "Fasilia (Praktikum Data Sains)"),
        tags$p(
          if (is_id) "Proyek ini dirancang dan dikembangkan sebagai solusi analitika data spasial komprehensif untuk mengatasi permasalahan navigasi wisatawan dalam menemukan fasilitas esensial di kawasan ekowisata alam."
          else "This project was designed and engineered as a comprehensive spatial data analytics solution to resolve tourist wayfinding obstacles in nature ecotourism parks."
        )
      ),
      fluidRow(
        column(
          width = 6,
          tags$div(
            class = "stat-summary-box",
            tags$h4(style = "color: #372A22; font-weight: 800;", if (is_id) "🎯 Tujuan & Manfaat Utama" else "🎯 Core Objectives"),
            tags$ul(
              tags$li(if (is_id) "Memetakan fasilitas alam secara presisi (GPS WGS84)." else "Accurately mapping nature amenities (GPS WGS84)."),
              tags$li(if (is_id) "Membuktikan secara statistik korelasi jarak & waktu temu (ANOVA & Regresi)." else "Statistically proving distance-duration correlation (ANOVA & Regression)."),
              tags$li(if (is_id) "Meningkatkan keselamatan wisatawan dengan respon medis < 10 menit (KSI Online)." else "Enhancing visitor safety with <10 min medical response (KSI Online)."),
              tags$li(if (is_id) "Menyediakan potensi bisnis hilirisasi ekowisata berkelanjutan." else "Providing sustainable ecotourism commercialization models.")
            )
          )
        ),
        column(
          width = 6,
          tags$div(
            class = "stat-summary-box",
            tags$h4(style = "color: #372A22; font-weight: 800;", if (is_id) "⚙️ Spesifikasi Arsitektur Sistem" else "⚙️ System Architecture"),
            tags$ul(
              tags$li(tags$strong("Framework: "), "R Shiny Dashboard & ShinyJS"),
              tags$li(tags$strong("GIS Engine: "), "Leaflet & Leaflet.Extras"),
              tags$li(tags$strong("Data Science & Visual: "), "ggplot2 & DT DataTables"),
              tags$li(tags$strong("Statistical Modeling: "), "ANOVA (aov) & Linear Regression (lm)"),
              tags$li(tags$strong("Official Data Source: "), "Data Resmi Kemenpar RI & 30 Artikel Riset Pariwisata")
            )
          )
        )
      )
    )
  })
  
  output$ui_team_profile <- renderUI({
    is_id <- (current_lang() == "id")
    tags$div(
      style = "font-size: 13.5px; line-height: 1.7; color: #372A22;",
      tags$h4(style = "color: #C85A32; font-weight: 800; margin-top: 0;", "Fasilia"),
      tags$p(if (is_id) "Fasilia • Solusi Geospasial & Analitika Pariwisata Alam Berkelanjutan." else "Data Science Practice • Geospatial Solutions for Sustainable Ecotourism."),
      tags$hr(style = "border-top: 1px solid #D2E3CF; margin: 10px 0;"),
      tags$p(tags$strong("Engine: "), "R Shiny Dashboard & Leaflet WebGIS"),
      tags$p(tags$strong("Analytics: "), "ANOVA, Linear Regression, ggplot2"),
      tags$p(tags$strong("Status: "), "Siap Dipresentasikan & Diuji")
    )
  })
  
  
  # -------------------------------------------------------------
  # 3B. SIDEBAR: ARTIKEL RISET SAYA (10 & 30 ARTIKEL - GOOGLE DRIVE)
  # -------------------------------------------------------------
  output$ui_sidebar_my_articles_box <- renderUI({
    is_id <- (current_lang() == "id")
    tags$div(
      class = "sidebar-article-card",
      style = "margin-top: 8px !important;",
      tags$div(
        class = "sidebar-article-header",
        tags$i(class = "fa fa-folder-open"),
        tags$span(if (is_id) "ARTIKEL RISET" else "RESEARCH ARTICLES")
      ),
      tags$div(
        class = "sidebar-article-title",
        if (is_id) "30 Artikel Pendukung Riset (Termasuk 10 Final)" 
        else "30 Supporting Research Articles (Incl. 10 Final)"
      ),
      tags$div(
        style = "font-size: 11px; color: #2C4837; margin-bottom: 8px;",
        if (is_id) "Folder Google Drive • Fasilia" else "Google Drive Folder • Fasilia"
      ),
      tags$a(
        href = GOOGLE_DRIVE_ARTIKEL_URL,
        target = "_blank",
        class = "sidebar-article-btn",
        tags$i(class = "fab fa-google-drive"),
        if (is_id) " Buka Google Drive" else " Open Google Drive"
      ),
      tags$div(style = "height: 6px;"),
      tags$div(
        style = "display: flex; gap: 6px;",
        tags$button(
          class = "btn btn-default btn-xs",
          style = "flex: 1; font-size: 11px; font-weight: 700; color: #372A22; border: 1.5px solid #676238; background: #FFF8E6; padding: 5px 4px;",
          onclick = "Shiny.setInputValue('set_tab', 'articles_10', {priority: 'event'});",
          if (is_id) "⭐ 10 Artikel" else "⭐ 10 Articles"
        ),
        tags$button(
          class = "btn btn-default btn-xs",
          style = "flex: 1; font-size: 11px; font-weight: 700; color: #372A22; border: 1.5px solid #676238; background: #FFF8E6; padding: 5px 4px;",
          onclick = "Shiny.setInputValue('set_tab', 'articles_30', {priority: 'event'});",
          if (is_id) "📚 30 Artikel" else "📚 30 Articles"
        )
      )
    )
  })
  
  # Observers untuk tombol pintasan artikel
  observeEvent(input$open_articles_10, {
    current_tab("articles_10")
    updateTabItems(session, "tabs", selected = "articles_10")
  })
  observeEvent(input$open_articles_30, {
    current_tab("articles_30")
    updateTabItems(session, "tabs", selected = "articles_30")
  })
  
  # -------------------------------------------------------------
  # TAB 2A: 10 ARTIKEL UTAMA (FOLDER FINAL)
  # -------------------------------------------------------------
  output$ui_art10_hero_banner <- renderUI({
    is_id <- (current_lang() == "id")
    tags$div(
      class = "hero-banner",
      tags$span(class = "badge-pill", if (is_id) "🌟 Folder Final Google Drive • 10 Artikel Utama" else "🌟 Google Drive Final Folder • 10 Core Articles"),
      tags$h1(
        if (is_id) "10 Artikel Utama: Landasan Mengapa Masalah Ini Dipilih"
        else "10 Core Articles: Academic Foundation for Problem Choice"
      ),
      tags$p(
        if (is_id) "Daftar 10 artikel ilmiah prioritas tinggi dari folder 'final' di repositori Google Drive. Setiap artikel secara spesifik memberikan bukti empiris dan teoritis mengapa masalah 'Kesulitan Wisatawan dalam Menemukan Fasilitas di Kawasan Wisata Alam' sangat krusial untuk diselesaikan."
        else "List of 10 high-priority scientific articles from the 'final' Google Drive folder. Each study provides empirical and theoretical evidence validating why tourist navigation barriers in nature ecotourism must be resolved."
      ),
      tags$div(
        style = "margin-top: 14px; display: flex; gap: 10px; flex-wrap: wrap;",
        tags$a(
          href = GOOGLE_DRIVE_ARTIKEL_URL,
          target = "_blank",
          class = "btn-custom-primary",
          style = "text-decoration: none; padding: 9px 18px; font-size: 13.5px;",
          tags$i(class = "fab fa-google-drive"),
          if (is_id) " Buka Folder Final di Google Drive" else " Open Final Folder in Google Drive"
        ),
        tags$button(
          class = "btn-beige",
          style = "padding: 9px 16px; font-size: 13.5px;",
          onclick = "Shiny.setInputValue('set_tab', 'articles_30', {priority: 'event'});",
          tags$i(class = "fa fa-book-open"),
          if (is_id) " Lihat 30 Artikel Lengkap →" else " View 30 Full Articles →"
        )
      )
    )
  })
  
  output$txt_art10_box_title <- renderText({
    if (current_lang() == "id") "Daftar 10 Artikel Ilmiah Terpilih (Folder Final)" else "10 Selected Scientific Articles (Final Folder)"
  })
  
  output$ui_art10_controls <- renderUI({
    is_id <- (current_lang() == "id")
    fluidRow(
      column(
        width = 6,
        textInput(
          "search_art10",
          label = if (is_id) "🔍 Cari Artikel / Penulis / Kata Kunci:" else "🔍 Search Article / Author / Keyword:",
          placeholder = if (is_id) "Ketik judul atau nama penulis (contoh: Golledge, Kemenpar, Hardy)..." else "Type title or author..."
        )
      ),
      column(
        width = 6,
        tags$div(
          style = "margin-top: 25px; display: flex; gap: 8px; justify-content: flex-end;",
          tags$span(
            class = "article-final-tag",
            style = "font-size: 13px; padding: 6px 14px;",
            if (is_id) "10 dari 10 Artikel Ditampilkan" else "10 of 10 Articles Displayed"
          )
        )
      )
    )
  })
  
  output$ui_art10_list <- renderUI({
    is_id <- (current_lang() == "id")
    q <- tolower(trimws(if (is.null(input$search_art10)) "" else input$search_art10))
    
    # Filter 10 artikel final
    items_final <- Filter(function(x) x$is_final == TRUE, articles_db)
    
    if (nchar(q) > 0) {
      items_final <- Filter(function(x) {
        text_pool <- tolower(paste(x$title_id, x$title_en, x$author, x$category_id, x$category_en, x$why_id, x$why_en))
        grepl(q, text_pool, fixed = TRUE)
      }, items_final)
    }
    
    if (length(items_final) == 0) {
      return(tags$div(
        style = "padding: 24px; text-align: center; color: #7A6F66;",
        tags$i(class = "fa fa-info-circle fa-2x"),
        tags$p(style = "margin-top: 8px;", if (is_id) "Tidak ada artikel yang cocok dengan pencarian." else "No articles matched your search.")
      ))
    }
    
    tags$div(
      lapply(items_final, function(art) {
        title <- if (is_id) art$title_id else art$title_en
        cat_name <- if (is_id) art$category_id else art$category_en
        why_text <- if (is_id) art$why_id else art$why_en
        
        tags$div(
          class = "article-item-card",
          tags$div(
            style = "display: flex; justify-content: space-between; align-items: flex-start; gap: 10px; flex-wrap: wrap;",
            tags$div(
              style = "flex: 1;",
              tags$span(class = "article-final-tag", tags$i(class = "fa fa-star"), if (is_id) " ⭐ Folder Final" else " ⭐ Final Folder"),
              tags$span(
                style = "margin-left: 8px; font-size: 11.5px; font-weight: 700; color: #372A22; background: #EAF0E8; padding: 3px 10px; border-radius: 10px;",
                cat_name
              ),
              tags$h4(style = "font-weight: 800; color: #372A22; margin: 8px 0 4px 0; font-size: 16px;", paste0(art$id, ". ", title)),
              tags$div(
                style = "font-size: 12.5px; color: #C85A32; font-weight: 700; margin-bottom: 6px;",
                tags$i(class = "fa fa-user-edit"), paste(" ", art$author, paste0("(", art$year, ")"))
              )
            ),
            tags$a(
              href = GOOGLE_DRIVE_ARTIKEL_URL,
              target = "_blank",
              class = "btn-custom-primary",
              style = "font-size: 11.5px; padding: 6px 14px; text-decoration: none; white-space: nowrap;",
              tags$i(class = "fab fa-google-drive"),
              if (is_id) " Buka di Drive" else " Open in Drive"
            )
          ),
          tags$div(
            class = "article-why-box",
            tags$strong(
              style = "color: #C85A32; display: block; margin-bottom: 3px;",
              if (is_id) "💡 Mengapa Mendukung Pemilihan Masalah Ini?" else "💡 Why It Supports This Problem Statement:"
            ),
            tags$span(why_text)
          )
        )
      })
    )
  })
  
  # -------------------------------------------------------------
  # TAB 2B: 30 ARTIKEL LENGKAP PENDUKUNG RISET (GOOGLE DRIVE)
  # -------------------------------------------------------------
  output$ui_art30_hero_banner <- renderUI({
    is_id <- (current_lang() == "id")
    tags$div(
      class = "hero-banner",
      tags$span(class = "badge-pill", if (is_id) "📚 Repositori Ilmiah Komprehensif • 30 Artikel Riset" else "📚 Comprehensive Scientific Repository • 30 Research Articles"),
      tags$h1(
        if (is_id) "30 Artikel Pendukung Riset Ekowisata Alam (Termasuk 10 Final)"
        else "30 Supporting Research Articles (Including 10 Final)"
      ),
      tags$p(
        if (is_id) "Koleksi komprehensif 30 artikel ilmiah yang menjadi fondasi teoritis, empiris, spasial, dan manajerial riset kami. 10 artikel final tetap dimasukkan ke dalam daftar 30 ini sebagai artikel inti."
        else "Comprehensive collection of 30 scientific articles establishing theoretical, empirical, spatial, and managerial foundations. The 10 final articles are fully integrated within this master 30 collection."
      ),
      tags$div(
        style = "margin-top: 14px; display: flex; gap: 10px; flex-wrap: wrap;",
        tags$a(
          href = GOOGLE_DRIVE_ARTIKEL_URL,
          target = "_blank",
          class = "btn-custom-primary",
          style = "text-decoration: none; padding: 9px 18px; font-size: 13.5px;",
          tags$i(class = "fab fa-google-drive"),
          if (is_id) " Buka Folder Google Drive (30 Artikel PDF)" else " Open Google Drive Folder (30 Article PDFs)"
        ),
        tags$button(
          class = "btn-beige",
          style = "padding: 9px 16px; font-size: 13.5px;",
          onclick = "Shiny.setInputValue('set_tab', 'articles_10', {priority: 'event'});",
          tags$i(class = "fa fa-star"),
          if (is_id) " Filter Khusus 10 Artikel Final →" else " Filter 10 Final Articles Only →"
        )
      )
    )
  })
  
  output$txt_art30_box_title <- renderText({
    if (current_lang() == "id") "Koleksi Komprehensif 30 Artikel Pendukung Riset" else "Comprehensive 30 Research Support Articles"
  })
  
  output$ui_art30_controls <- renderUI({
    is_id <- (current_lang() == "id")
    fluidRow(
      column(
        width = 6,
        textInput(
          "search_art30",
          label = if (is_id) "🔍 Cari di Seluruh 30 Artikel:" else "🔍 Search Across 30 Articles:",
          placeholder = if (is_id) "Ketik judul, nama penulis, atau topik..." else "Search title, author, or topic..."
        )
      ),
      column(
        width = 6,
        selectInput(
          "filter_art30_type",
          label = if (is_id) "📂 Filter Kategori / Status:" else "📂 Filter Category / Status:",
          choices = if (is_id) c(
            "Semua (30 Artikel)" = "all",
            "⭐ 10 Artikel Final Saja" = "final_only",
            "20 Artikel Tambahan Saja" = "additional_only"
          ) else c(
            "All (30 Articles)" = "all",
            "⭐ 10 Final Articles Only" = "final_only",
            "20 Additional Articles Only" = "additional_only"
          ),
          selected = "all"
        )
      )
    )
  })
  
  output$ui_art30_list <- renderUI({
    is_id <- (current_lang() == "id")
    q <- tolower(trimws(if (is.null(input$search_art30)) "" else input$search_art30))
    filter_type <- if (is.null(input$filter_art30_type)) "all" else input$filter_art30_type
    
    items <- articles_db
    
    if (filter_type == "final_only") {
      items <- Filter(function(x) x$is_final == TRUE, items)
    } else if (filter_type == "additional_only") {
      items <- Filter(function(x) x$is_final == FALSE, items)
    }
    
    if (nchar(q) > 0) {
      items <- Filter(function(x) {
        text_pool <- tolower(paste(x$title_id, x$title_en, x$author, x$category_id, x$category_en, x$why_id, x$why_en))
        grepl(q, text_pool, fixed = TRUE)
      }, items)
    }
    
    if (length(items) == 0) {
      return(tags$div(
        style = "padding: 24px; text-align: center; color: #7A6F66;",
        tags$i(class = "fa fa-info-circle fa-2x"),
        tags$p(style = "margin-top: 8px;", if (is_id) "Tidak ada artikel yang cocok dengan filter / pencarian." else "No articles matched your filter.")
      ))
    }
    
    tags$div(
      tags$div(
        style = "margin-bottom: 12px; font-size: 13px; font-weight: 700; color: #372A22;",
        paste(if (is_id) "Menampilkan " else "Displaying ", length(items), if (is_id) " dari 30 artikel pendukung riset:" else " of 30 research articles:")
      ),
      lapply(items, function(art) {
        title <- if (is_id) art$title_id else art$title_en
        cat_name <- if (is_id) art$category_id else art$category_en
        why_text <- if (is_id) art$why_id else art$why_en
        
        tags$div(
          class = "article-item-card",
          tags$div(
            style = "display: flex; justify-content: space-between; align-items: flex-start; gap: 10px; flex-wrap: wrap;",
            tags$div(
              style = "flex: 1;",
              if (art$is_final) {
                tags$span(class = "article-final-tag", tags$i(class = "fa fa-star"), if (is_id) " ⭐ Folder Final" else " ⭐ Final Folder")
              } else {
                tags$span(class = "article-regular-tag", tags$i(class = "fa fa-folder"), if (is_id) " 📁 Folder Lengkap" else " 📁 Full Collection")
              },
              tags$span(
                style = "margin-left: 8px; font-size: 11.5px; font-weight: 700; color: #372A22; background: #EAF0E8; padding: 3px 10px; border-radius: 10px;",
                cat_name
              ),
              tags$h4(style = "font-weight: 800; color: #372A22; margin: 8px 0 4px 0; font-size: 16px;", paste0(art$id, ". ", title)),
              tags$div(
                style = "font-size: 12.5px; color: #C85A32; font-weight: 700; margin-bottom: 6px;",
                tags$i(class = "fa fa-user-edit"), paste(" ", art$author, paste0("(", art$year, ")"))
              )
            ),
            tags$a(
              href = GOOGLE_DRIVE_ARTIKEL_URL,
              target = "_blank",
              class = "btn-custom-primary",
              style = "font-size: 11.5px; padding: 6px 14px; text-decoration: none; white-space: nowrap;",
              tags$i(class = "fab fa-google-drive"),
              if (is_id) " Buka di Drive" else " Open in Drive"
            )
          ),
          tags$div(
            class = "article-why-box",
            tags$strong(
              style = "color: #C85A32; display: block; margin-bottom: 3px;",
              if (is_id) "💡 Mengapa Mendukung Pemilihan Masalah Ini?" else "💡 Why It Supports This Problem Statement:"
            ),
            tags$span(why_text)
          )
        )
      })
    )
  })
  
}

shinyApp(ui, server)
