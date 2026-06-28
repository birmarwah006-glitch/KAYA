// lib/models/item_model.dart

class Item {
  final int id;
  final String imageUrl;
  final String title;
  final List<String> tags;
  final String brand;
  final String category;
  final double? score; // algo ranking score, null when unranked

  const Item({
    required this.id,
    required this.imageUrl,
    required this.title,
    required this.tags,
    this.brand = '',
    this.category = '',
    this.score,
  });

  // Parses a row from the Supabase items table (via /feed endpoint)
  factory Item.fromJson(Map<String, dynamic> j) => Item(
        id: (j['id'] as num).toInt(),
        imageUrl: j['image_url'] ?? '',
        title: j['title'] ?? '',
        tags: j['tags'] == null ? [] : List<String>.from(j['tags'] as List),
        brand: j['brand'] ?? '',
        category: j['category'] ?? '',
        score: j['score'] != null ? (j['score'] as num).toDouble() : null,
      );
}

// ─────────────────────────────────────────────
// 50 Mock items (used as offline fallback)
// ─────────────────────────────────────────────
class MockData {
  static final List<Item> items = [
    Item(id: 0,  imageUrl: 'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?w=600', title: 'Silk Organza Gown',        tags: ['Couture', 'Evening']),
    Item(id: 1,  imageUrl: 'https://images.unsplash.com/photo-1539109136881-3be0616acf4b?w=600', title: 'Structured Wool Blazer',   tags: ['Tailored', 'Power Dressing']),
    Item(id: 2,  imageUrl: 'https://images.unsplash.com/photo-1515886657613-9f3515b0c78f?w=600', title: 'Cashmere Knit Set',        tags: ['Casuals', 'Loungewear']),
    Item(id: 3,  imageUrl: 'https://images.unsplash.com/photo-1485462537746-965f33f7f6a7?w=600', title: 'Crystal-Strap Sandal',     tags: ['Footwear', 'Statement']),
    Item(id: 4,  imageUrl: 'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=600', title: 'Intrecciato Mini Pouch',    tags: ['Accessories', 'BV']),
    Item(id: 5,  imageUrl: 'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=600', title: 'Oversized Trench Coat',    tags: ['Outerwear', 'Classic']),
    Item(id: 6,  imageUrl: 'https://images.unsplash.com/photo-1509631179647-0177331693ae?w=600', title: 'Pleated Midi Skirt',       tags: ['Occasion', 'Feminine']),
    Item(id: 7,  imageUrl: 'https://images.unsplash.com/photo-1469334031218-e382a71b716b?w=600', title: 'Leather Wrap Dress',       tags: ['Evening', 'Leather']),
    Item(id: 8,  imageUrl: 'https://images.unsplash.com/photo-1496747611176-843222e1e57c?w=600', title: 'Broderie Top',             tags: ['Summer', 'Day Wear']),
    Item(id: 9,  imageUrl: 'https://images.unsplash.com/photo-1434389677669-e08b4cac3105?w=600', title: 'Wide-Leg Tailored Pant',  tags: ['Tailored', 'Modern']),
    Item(id: 10, imageUrl: 'https://images.unsplash.com/photo-1520367745676-56196632073f?w=600', title: 'Quilted Chain Bag',        tags: ['Accessories', 'Investment']),
    Item(id: 11, imageUrl: 'https://images.unsplash.com/photo-1586790170083-2f9ceadc732d?w=600', title: 'Linen Shirt Dress',        tags: ['Resort', 'Minimal']),
    Item(id: 12, imageUrl: 'https://images.unsplash.com/photo-1552902865-b72c031ac5ea?w=600', title: 'Statement Gold Cuff',       tags: ['Jewellery', 'Gold']),
    Item(id: 13, imageUrl: 'https://images.unsplash.com/photo-1544441893-675973e31985?w=600', title: 'Slip Satin Midi Dress',    tags: ['Evening', '90s Revival']),
    Item(id: 14, imageUrl: 'https://images.unsplash.com/photo-1525507119028-ed4c629a60a3?w=600', title: 'Monogram Silk Scarf',     tags: ['Accessories', 'Heritage']),
    Item(id: 15, imageUrl: 'https://images.unsplash.com/photo-1594938298603-c8148c4b4f5a?w=600', title: 'Biker Leather Jacket',    tags: ['Outerwear', 'Edge']),
    Item(id: 16, imageUrl: 'https://images.unsplash.com/photo-1566206091558-7f218b696731?w=600', title: 'Floral Jacquard Coat',    tags: ['Couture', 'AW']),
    Item(id: 17, imageUrl: 'https://images.unsplash.com/photo-1519657337289-077653f724ed?w=600', title: 'Ballet Flat Leather',     tags: ['Footwear', 'Quiet Luxury']),
    Item(id: 18, imageUrl: 'https://images.unsplash.com/photo-1594938298603-c8148c4b4f5a?w=600', title: 'Velvet Evening Bag',      tags: ['Accessories', 'Evening']),
    Item(id: 19, imageUrl: 'https://images.unsplash.com/photo-1559563458-527698bf5295?w=600', title: 'Tailored Short Suit',      tags: ['Power', 'Summer']),
    Item(id: 20, imageUrl: 'https://images.unsplash.com/photo-1509631179647-0177331693ae?w=600', title: 'Off-Shoulder Silk Top',   tags: ['Evening', 'Summer']),
    Item(id: 21, imageUrl: 'https://images.unsplash.com/photo-1515886657613-9f3515b0c78f?w=600', title: 'Camel Wrap Coat',         tags: ['Outerwear', 'Timeless']),
    Item(id: 22, imageUrl: 'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?w=600', title: 'Halter Neck Gown',        tags: ['Gala', 'Couture']),
    Item(id: 23, imageUrl: 'https://images.unsplash.com/photo-1539109136881-3be0616acf4b?w=600', title: 'Double-Breasted Jacket',  tags: ['Tailored', 'AW']),
    Item(id: 24, imageUrl: 'https://images.unsplash.com/photo-1485462537746-965f33f7f6a7?w=600', title: 'Pointed Toe Pump',        tags: ['Footwear', 'Classic']),
    Item(id: 25, imageUrl: 'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=600', title: 'Croc Embossed Tote',       tags: ['Accessories', 'Day']),
    Item(id: 26, imageUrl: 'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=600', title: 'Padded Down Vest',        tags: ['Sport Luxe', 'AW']),
    Item(id: 27, imageUrl: 'https://images.unsplash.com/photo-1509631179647-0177331693ae?w=600', title: 'Asymmetric Hem Dress',    tags: ['Occasion', 'Modern']),
    Item(id: 28, imageUrl: 'https://images.unsplash.com/photo-1469334031218-e382a71b716b?w=600', title: 'Sheer Organza Blouse',    tags: ['Evening', 'Sheer']),
    Item(id: 29, imageUrl: 'https://images.unsplash.com/photo-1496747611176-843222e1e57c?w=600', title: 'Raw Hem Denim',           tags: ['Casuals', 'Denim']),
    Item(id: 30, imageUrl: 'https://images.unsplash.com/photo-1434389677669-e08b4cac3105?w=600', title: 'Palazzo Silk Pants',      tags: ['Resort', 'Evening']),
    Item(id: 31, imageUrl: 'https://images.unsplash.com/photo-1520367745676-56196632073f?w=600', title: 'Pearl Drop Earrings',     tags: ['Jewellery', 'Pearl']),
    Item(id: 32, imageUrl: 'https://images.unsplash.com/photo-1586790170083-2f9ceadc732d?w=600', title: 'Linen Blazer Dress',      tags: ['Day', 'SS']),
    Item(id: 33, imageUrl: 'https://images.unsplash.com/photo-1552902865-b72c031ac5ea?w=600', title: 'Gold Serpent Bracelet',    tags: ['Jewellery', 'Statement']),
    Item(id: 34, imageUrl: 'https://images.unsplash.com/photo-1544441893-675973e31985?w=600', title: 'Spaghetti Strap Slip',     tags: ['Minimal', 'Evening']),
    Item(id: 35, imageUrl: 'https://images.unsplash.com/photo-1525507119028-ed4c629a60a3?w=600', title: 'Printed Silk Kimono',     tags: ['Resort', 'Print']),
    Item(id: 36, imageUrl: 'https://images.unsplash.com/photo-1594938298603-c8148c4b4f5a?w=600', title: 'Moto Suede Jacket',       tags: ['Outerwear', 'Suede']),
    Item(id: 37, imageUrl: 'https://images.unsplash.com/photo-1566206091558-7f218b696731?w=600', title: 'Brocade Evening Jacket',  tags: ['Couture', 'Festive']),
    Item(id: 38, imageUrl: 'https://images.unsplash.com/photo-1519657337289-077653f724ed?w=600', title: 'Mule Block Heel',         tags: ['Footwear', 'Day']),
    Item(id: 39, imageUrl: 'https://images.unsplash.com/photo-1559563458-527698bf5295?w=600', title: 'Cropped Utility Jacket',   tags: ['Casuals', 'Utility']),
    Item(id: 40, imageUrl: 'https://images.unsplash.com/photo-1509631179647-0177331693ae?w=600', title: 'Floor-Length Kaftan',     tags: ['Resort', 'Evening']),
    Item(id: 41, imageUrl: 'https://images.unsplash.com/photo-1515886657613-9f3515b0c78f?w=600', title: 'Ribbed Polo Neck',        tags: ['Casuals', 'AW']),
    Item(id: 42, imageUrl: 'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?w=600', title: 'Strapless Column Gown',   tags: ['Gala', 'Minimal']),
    Item(id: 43, imageUrl: 'https://images.unsplash.com/photo-1539109136881-3be0616acf4b?w=600', title: 'Herringbone Waistcoat',   tags: ['Tailored', 'Layering']),
    Item(id: 44, imageUrl: 'https://images.unsplash.com/photo-1485462537746-965f33f7f6a7?w=600', title: 'Strappy Heeled Sandal',   tags: ['Footwear', 'Summer']),
    Item(id: 45, imageUrl: 'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=600', title: 'Woven Raffia Bag',         tags: ['Accessories', 'Summer']),
    Item(id: 46, imageUrl: 'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=600', title: 'Shearling Aviator',       tags: ['Outerwear', 'AW']),
    Item(id: 47, imageUrl: 'https://images.unsplash.com/photo-1509631179647-0177331693ae?w=600', title: 'Cut-Out Midi Dress',      tags: ['Evening', 'Cutout']),
    Item(id: 48, imageUrl: 'https://images.unsplash.com/photo-1469334031218-e382a71b716b?w=600', title: 'Chiffon Wrap Blouse',     tags: ['Day', 'Layering']),
    Item(id: 49, imageUrl: 'https://images.unsplash.com/photo-1496747611176-843222e1e57c?w=600', title: 'High-Rise Straight Leg',  tags: ['Denim', 'Classic']),
  ];
}