import 'dart:convert';

import 'package:http/http.dart' as http;

String apiUrl = 'https://3ffc-116-206-9-62.ngrok-free.app/api';
String storageUrl = 'https://3ffc-116-206-9-62.ngrok-free.app/storage/';

class API {
  postRequest({
    required String route,
    required Map<String, String> data,
  }) async {
    String apiUrl = 'https://3ffc-116-206-9-62.ngrok-free.app/api';
    String url = apiUrl + route;

    return await http.post(
      Uri.parse(url),
      body: jsonEncode(data), 
      headers: _header(),
    );
  }

  _header() =>
      {'Content-type': 'application/json', 'Accept': 'application/json'};
}

class Peminjaman {
  final int id;
  final int peminjaman_id;
  final int userId;
  final String statusPeminjaman;
  final String tanggalPeminjaman;
  final String tanggalPengembalian;
  final int jumlahBuku;
  final String kodePeminjaman;
  final int bukuId;
  final String judul;
  final String cover;
  final String penulis;
  final String penerbit;
  final int tahunTerbit;
  final int jumlahHalaman;
  final String keteranganLainnya;
  final List<String>? kategoriBuku; // Nullable list
  final bool isEnableToBorrow;
  final bool isBorrowedByUser;
  final bool isBookmarkedByUser;
  final bool hasReviewed;
  final int? rating;
  final int totalUlasan;
  final String createdAt;

  Peminjaman({
    required this.id,
    required this.peminjaman_id,
    required this.userId,
    required this.statusPeminjaman,
    required this.tanggalPeminjaman,
    required this.tanggalPengembalian,
    required this.jumlahBuku,
    required this.kodePeminjaman,
    required this.bukuId,
    required this.judul,
    required this.cover,
    required this.penulis,
    required this.penerbit,
    required this.tahunTerbit,
    required this.jumlahHalaman,
    required this.keteranganLainnya,
    this.kategoriBuku, // Nullable list
    required this.isEnableToBorrow,
    required this.isBorrowedByUser,
    required this.isBookmarkedByUser,
    required this.hasReviewed,
    this.rating,
    required this.totalUlasan,
    required this.createdAt,
  });
}


class Buku {
  final int id;
  final int buku_id;
  final String judul;
  final String cover;
  final String penulis;
  final String penerbit;
  final int tahunTerbit;
  final int jumlahHalaman;
  final String deskripsiBuku;
  final List<String> kategoriBuku;
  final bool isEnableToBorrow;
  final bool isBorrowedByUser;
  final bool isBookmarkedByUser;
  final bool waitingPeminjaman;
  final int? rating; // Change int? to double?
  final int totalUlasan;

  Buku({
    required this.id,
    required this.buku_id,
    required this.judul,
    required this.cover,
    required this.penulis,
    required this.penerbit,
    required this.tahunTerbit,
    required this.jumlahHalaman,
    required this.deskripsiBuku,
    required this.kategoriBuku,
    required this.isEnableToBorrow,
    required this.isBorrowedByUser,
    required this.isBookmarkedByUser,
    required this.waitingPeminjaman,
    required this.rating,
    required this.totalUlasan,
  });
}

class UlasanBuku {
  int? id;
  int? rating;
  String? username;
  String? ulasan;
  String? judul;
  String? createdAt;

  UlasanBuku(
      {this.id,
      this.rating,
      this.username,
      this.ulasan,
      this.judul,
      this.createdAt});

  UlasanBuku.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    rating = json['rating'];
    username = json['username'];
    ulasan = json['ulasan'];
    judul = json['judul'];
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['rating'] = this.rating;
    data['username'] = this.username;
    data['ulasan'] = this.ulasan;
    data['judul'] = this.judul;
    data['created_at'] = this.createdAt;
    return data;
  }
}

class KoleksiPribadi {
  int? id;
  int? buku_id;
  String? judul;
  String? cover;
  String? penulis;
  String? penerbit;
  int? tahunTerbit;
  int? jumlahHalaman;
  String? deskripsiBuku;
  List<String>? kategoriBuku;
  int? rating;
  int? totalUlasan;
  bool? isEnableToBorrow;
  bool? isBorrowedByUser;
  bool? waitingPeminjaman;
  bool? isBookmarkedByUser;

  KoleksiPribadi(
      {this.id,
      this.buku_id,
      this.judul,
      this.cover,
      this.penulis,
      this.penerbit,
      this.tahunTerbit,
      this.jumlahHalaman,
      this.deskripsiBuku,
      this.kategoriBuku,
      this.rating,
      this.totalUlasan,
      this.isEnableToBorrow,
      this.isBorrowedByUser,
      this.waitingPeminjaman,
      this.isBookmarkedByUser});

  KoleksiPribadi.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    buku_id = json['buku_id'];
    judul = json['judul'];
    cover = json['cover'];
    penulis = json['penulis'];
    penerbit = json['penerbit'];
    tahunTerbit = json['tahun_terbit'];
    jumlahHalaman = json['jumlah_halaman'];
    deskripsiBuku = json['deskripsi_buku'];
    kategoriBuku = json['kategori_buku'].cast<String>();
    rating = json['rating'];
    totalUlasan = json['total_ulasan'];
    isEnableToBorrow = json['is_enable_to_borrow'];
    isBorrowedByUser = json['is_borrowed_by_user'];
    isBookmarkedByUser = json['is_bookmarked_by_user'];
    waitingPeminjaman = json['waiting_peminjaman'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['buku_id'] = this.buku_id;
    data['judul'] = this.judul;
    data['cover'] = this.cover;
    data['penulis'] = this.penulis;
    data['penerbit'] = this.penerbit;
    data['tahun_terbit'] = this.tahunTerbit;
    data['jumlah_halaman'] = this.jumlahHalaman;
    data['deskripsi_buku'] = this.deskripsiBuku;
    data['kategori_buku'] = this.kategoriBuku;
    data['rating'] = this.rating;
    data['total_ulasan'] = this.totalUlasan;
    data['is_enable_to_borrow'] = this.isEnableToBorrow;
    data['is_borrowed_by_user'] = this.isBorrowedByUser;
    data['is_bookmarked_by_user'] = this.isBookmarkedByUser;
    return data;
  }
}

class Denda {
  int? id;
  int? dendaId;
  String? kategoriDenda;
  int? totalDenda;
  String? statusDenda;
  int? jumlahDibayar;
  String? createdAt;
  String? statusPeminjaman;
  String? kodePeminjaman;
  String? tanggalPeminjaman;
  String? tanggalPengembalian;
  String? judul;
  String? cover;
  String? penulis;
  String? penerbit;
  int? tahunTerbit;

  Denda(
      {this.id,
      this.dendaId,
      this.kategoriDenda,
      this.totalDenda,
      this.statusDenda,
      this.jumlahDibayar,
      this.createdAt,
      this.statusPeminjaman,
      this.kodePeminjaman,
      this.tanggalPeminjaman,
      this.tanggalPengembalian,
      this.judul,
      this.cover,
      this.penulis,
      this.penerbit,
      this.tahunTerbit});

  Denda.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    dendaId = json['denda_id'];
    kategoriDenda = json['kategori_denda'];
    totalDenda = json['total_denda'];
    statusDenda = json['status_denda'];
    jumlahDibayar = json['jumlah_dibayar'];
    createdAt = json['created_at'];
    statusPeminjaman = json['status_peminjaman'];
    kodePeminjaman = json['kode_peminjaman'];
    tanggalPeminjaman = json['tanggal_peminjaman'];
    tanggalPengembalian = json['tanggal_pengembalian'];
    judul = json['judul'];
    cover = json['cover'];
    penulis = json['penulis'];
    penerbit = json['penerbit'];
    tahunTerbit = json['tahun_terbit'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['denda_id'] = this.dendaId;
    data['kategori_denda'] = this.kategoriDenda;
    data['total_denda'] = this.totalDenda;
    data['status_denda'] = this.statusDenda;
    data['jumlah_dibayar'] = this.jumlahDibayar;
    data['created_at'] = this.createdAt;
    data['status_peminjaman'] = this.statusPeminjaman;
    data['kode_peminjaman'] = this.kodePeminjaman;
    data['tanggal_peminjaman'] = this.tanggalPeminjaman;
    data['tanggal_pengembalian'] = this.tanggalPengembalian;
    data['judul'] = this.judul;
    data['cover'] = this.cover;
    data['penulis'] = this.penulis;
    data['penerbit'] = this.penerbit;
    data['tahun_terbit'] = this.tahunTerbit;
    return data;
  }
}

class User {
  int? id;
  int? userId;
  String? role;
  String? email;
  String? username;
  String? password;
  String? namaLengkap;
  String? alamat;
  String? noTelepon;
  String? tanggalLahir;
  String? jenisKelamin;
  int? isActive;
  Null? avatar;
  int? isEnable;

  User(
      {this.id,
      this.userId,
      this.role,
      this.email,
      this.username,
      this.password,
      this.namaLengkap,
      this.alamat,
      this.noTelepon,
      this.tanggalLahir,
      this.jenisKelamin,
      this.isActive,
      this.avatar,
      this.isEnable});

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'];
    role = json['role'];
    email = json['email'];
    username = json['username'];
    password = json['password'];
    namaLengkap = json['nama_lengkap'];
    alamat = json['alamat'];
    noTelepon = json['no_telepon'];
    tanggalLahir = json['tanggal_lahir'];
    jenisKelamin = json['jenis_kelamin'];
    isActive = json['is_active'];
    avatar = json['avatar'];
    isEnable = json['is_enable'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['user_id'] = this.userId;
    data['role'] = this.role;
    data['email'] = this.email;
    data['username'] = this.username;
    data['password'] = this.password;
    data['nama_lengkap'] = this.namaLengkap;
    data['alamat'] = this.alamat;
    data['no_telepon'] = this.noTelepon;
    data['tanggal_lahir'] = this.tanggalLahir;
    data['jenis_kelamin'] = this.jenisKelamin;
    data['is_active'] = this.isActive;
    data['avatar'] = this.avatar;
    data['is_enable'] = this.isEnable;
    return data;
  }
}
