# Owner account
Owner.find_or_create_by!(email: "owner@nailsync.com") do |o|
  o.password = "nailsync123"
end
puts "Owner seeded."

# Technicians
%w[Amy Lisa Maria Cindy Jenny Tracy Ruby Michelle].each do |name|
  Technician.find_or_create_by!(name: name)
end
puts "#{Technician.count} technicians seeded."

# Catalog services
services = [
  # NAILS
  { name: "Manicure",              price: 25.00, duration_minutes: 30, category: "NAILS" },
  { name: "Pedicure",              price: 35.00, duration_minutes: 45, category: "NAILS" },
  { name: "Gel Manicure",          price: 40.00, duration_minutes: 45, category: "NAILS" },
  { name: "Gel Pedicure",          price: 50.00, duration_minutes: 60, category: "NAILS" },
  { name: "Acrylic Full Set",      price: 55.00, duration_minutes: 75, category: "NAILS" },
  { name: "Acrylic Fill",          price: 35.00, duration_minutes: 45, category: "NAILS" },
  { name: "Pink & White Full Set", price: 65.00, duration_minutes: 90, category: "NAILS" },
  { name: "Dip Powder",            price: 45.00, duration_minutes: 50, category: "NAILS" },
  { name: "French Tips",           price: 10.00, duration_minutes: 15, category: "NAILS" },
  { name: "Nail Art (per nail)",   price:  5.00, duration_minutes: 10, category: "NAILS" },
  { name: "Nail Removal",          price: 15.00, duration_minutes: 20, category: "NAILS" },
  { name: "Mani & Pedi Combo",     price: 55.00, duration_minutes: 70, category: "NAILS" },
  { name: "Gel Mani & Pedi Combo", price: 80.00, duration_minutes: 90, category: "NAILS" },
  # WAXING
  { name: "Eyebrow Wax",   price: 12.00, duration_minutes: 15, category: "WAXING" },
  { name: "Lip Wax",       price:  8.00, duration_minutes: 10, category: "WAXING" },
  { name: "Chin Wax",      price:  8.00, duration_minutes: 10, category: "WAXING" },
  { name: "Full Face Wax", price: 30.00, duration_minutes: 30, category: "WAXING" },
  { name: "Underarm Wax",  price: 20.00, duration_minutes: 15, category: "WAXING" },
  { name: "Half Leg Wax",  price: 35.00, duration_minutes: 30, category: "WAXING" },
  { name: "Full Leg Wax",  price: 55.00, duration_minutes: 45, category: "WAXING" },
  { name: "Bikini Wax",    price: 35.00, duration_minutes: 30, category: "WAXING" },
  # FACIAL
  { name: "Basic Facial",          price:  50.00, duration_minutes: 45, category: "FACIAL" },
  { name: "Deep Cleansing Facial", price:  70.00, duration_minutes: 60, category: "FACIAL" },
  { name: "Anti-Aging Facial",     price:  85.00, duration_minutes: 60, category: "FACIAL" },
  { name: "Microdermabrasion",     price:  95.00, duration_minutes: 60, category: "FACIAL" },
  # MASSAGE
  { name: "30 Min Swedish",     price:  45.00, duration_minutes: 30, category: "MASSAGE" },
  { name: "60 Min Swedish",     price:  75.00, duration_minutes: 60, category: "MASSAGE" },
  { name: "90 Min Swedish",     price: 100.00, duration_minutes: 90, category: "MASSAGE" },
  { name: "60 Min Deep Tissue", price:  85.00, duration_minutes: 60, category: "MASSAGE" },
  { name: "Hot Stone Massage",  price:  90.00, duration_minutes: 60, category: "MASSAGE" },
  { name: "Couples Massage",    price: 160.00, duration_minutes: 60, category: "MASSAGE" }
]

services.each do |attrs|
  CatalogService.find_or_create_by!(name: attrs[:name], category: attrs[:category]) do |s|
    s.price            = attrs[:price]
    s.duration_minutes = attrs[:duration_minutes]
  end
end
puts "#{CatalogService.count} catalog services seeded."
