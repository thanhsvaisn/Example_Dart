import 'dart:convert';
import 'dart:io';

// --- 1. Class Order (Giữ nguyên) ---
class Order {
  String item;
  String itemName;
  double price;
  String currency;
  int quantity;

  Order({
    required this.item,
    required this.itemName,
    required this.price,
    required this.currency,
    required this.quantity,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      item: json['Item'] as String,
      itemName: json['ItemName'] as String,
      price: (json['Price'] as num).toDouble(),
      currency: json['Currency'] as String,
      quantity: json['Quantity'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Item': item,
      'ItemName': itemName,
      'Price': price,
      'Currency': currency,
      'Quantity': quantity,
    };
  }
}

// --- MAIN PROGRAM ---
void main() {
  // Dữ liệu mẫu ban đầu
  String jsonString =
      '[{"Item": "A1000","ItemName": "Iphone 15","Price": 1200,"Currency": "USD","Quantity": 1},{"Item": "A1001","ItemName": "Iphone 16","Price": 1500,"Currency": "USD","Quantity": 1}]';

  List<Order> orders = [];

  // Khởi tạo dữ liệu từ JSON
  try {
    List<dynamic> jsonList = jsonDecode(jsonString);
    orders = jsonList.map((json) => Order.fromJson(json)).toList();
  } catch (e) {
    print('Lỗi khởi tạo dữ liệu: $e');
    orders = [];
  }

  // VÒNG LẶP MENU CHÍNH
  while (true) {
    print('\n================ QUẢN LÝ ĐƠN HÀNG ================');
    print('1. Hiển thị danh sách đơn hàng');
    print('2. Thêm đơn hàng mới');
    print('3. Tìm kiếm đơn hàng (theo tên)');
    print('4. Lưu file JSON và Thoát');
    print('==================================================');
    stdout.write('Chọn chức năng (1-4): ');

    String? choice = stdin.readLineSync();

    switch (choice) {
      case '1':
        print('\n--- DANH SÁCH ĐƠN HÀNG ---');
        displayOrders(orders);
        break;

      case '2':
        print('\n--- THÊM ĐƠN HÀNG MỚI ---');
        Order newOrder = inputOrder();
        orders.add(newOrder);
        print('-> Đã thêm thành công!');
        break;

      case '3':
        print('\n--- TÌM KIẾM ĐƠN HÀNG ---');
        stdout.write('Nhập tên sản phẩm cần tìm: ');
        String? keyword = stdin.readLineSync();
        searchOrder(orders, keyword);
        break;

      case '4':
        print('\n--- LƯU VÀ THOÁT ---');
        saveOrdersToFile(orders, 'order.json');
        print('Chương trình kết thúc. Tạm biệt!');
        exit(0); // Thoát chương trình

      default:
        print('\n[!] Lựa chọn không hợp lệ. Vui lòng chọn lại (1-4).');
    }

    // Dừng màn hình một chút để người dùng kịp đọc kết quả trước khi hiện lại menu
    if (choice != '4') {
      stdout.write('\nNhấn Enter để quay lại menu...');
      stdin.readLineSync();
    }
  }
}

// --- CÁC HÀM HỖ TRỢ (HELPER FUNCTIONS) ---

// Hiển thị danh sách
void displayOrders(List<Order> orders) {
  if (orders.isEmpty) {
    print("Danh sách trống.");
    return;
  }
  print(
      '${"Mã SP".padRight(10)} | ${"Tên Sản Phẩm".padRight(20)} | ${"Giá".padRight(10)} | ${"Tiền tệ".padRight(8)} | ${"SL".padRight(5)}');
  print('-' * 65);

  for (var order in orders) {
    print(
        '${order.item.padRight(10)} | ${order.itemName.padRight(20)} | ${order.price.toString().padRight(10)} | ${order.currency.padRight(8)} | ${order.quantity.toString().padRight(5)}');
  }
}

// Nhập liệu
Order inputOrder() {
  stdout.write('Nhập mã sản phẩm (Item): ');
  String item = stdin.readLineSync() ?? "";

  stdout.write('Nhập tên sản phẩm (ItemName): ');
  String itemName = stdin.readLineSync() ?? "";

  double price = 0.0;
  while (true) {
    stdout.write('Nhập giá (Price): ');
    try {
      price = double.parse(stdin.readLineSync()!);
      break;
    } catch (e) {
      print('Giá phải là số. Nhập lại.');
    }
  }

  stdout.write('Nhập tiền tệ (Currency): ');
  String currency = stdin.readLineSync() ?? "USD";
  if (currency.isEmpty) currency = "USD";

  int quantity = 0;
  while (true) {
    stdout.write('Nhập số lượng (Quantity): ');
    try {
      quantity = int.parse(stdin.readLineSync()!);
      break;
    } catch (e) {
      print('Số lượng phải là số nguyên. Nhập lại.');
    }
  }

  return Order(
    item: item,
    itemName: itemName,
    price: price,
    currency: currency,
    quantity: quantity,
  );
}

// Tìm kiếm (Đã tách ra thành hàm riêng cho gọn Main)
void searchOrder(List<Order> orders, String? keyword) {
  if (keyword != null && keyword.isNotEmpty) {
    List<Order> results = orders.where((order) {
      return order.itemName.toLowerCase().contains(keyword.toLowerCase());
    }).toList();

    if (results.isEmpty) {
      print('Không tìm thấy sản phẩm nào chứa: "$keyword"');
    } else {
      print('Tìm thấy ${results.length} kết quả:');
      displayOrders(results);
    }
  } else {
    print('Bạn chưa nhập từ khóa.');
  }
}

// Ghi file
void saveOrdersToFile(List<Order> orders, String filename) {
  try {
    List<Map<String, dynamic>> jsonList =
    orders.map((order) => order.toJson()).toList();

    JsonEncoder encoder = JsonEncoder.withIndent('  ');
    String jsonString = encoder.convert(jsonList);

    File file = File(filename);
    file.writeAsStringSync(jsonString);

    print('Đã lưu dữ liệu vào file "$filename".');
  } catch (e) {
    print('Lỗi khi ghi file: $e');
  }
}