# ☕ Coffee Shop eCommerce App - Design Guide

## Overview
This application has been completely redesigned with a modern coffee-themed design system. The design emphasizes warmth, comfort, and sophistication - reflecting the premium coffee shop experience.

---

## 🎨 Color Palette

### Primary Colors
- **kEspresso** `#3E2723` - Deep espresso brown for primary dark text and accents
- **kCoffeeBean** `#5D4037` - Rich coffee bean brown for primary buttons and important elements
- **kMocha** `#795548` - Warm mocha for secondary text and subtle elements

### Secondary Colors
- **kLatte** `#BCAAA4` - Creamy latte for borders and disabled states
- **kCream** `#EFEBE9` - Cream background color for main app background
- **kFoam** `#FAF8F7` - Foam white for cards and surfaces

### Accent Colors
- **kCaramel** `#D4A574` - Caramel accent for highlights and badges
- **kCinnamon** `#B7856F` - Cinnamon for warm accents

---

## 🔤 Typography

**Font Family:** Poppins (via Google Fonts)

### Font Weights Used:
- **Regular (400)** - Body text, descriptions
- **Medium (500)** - Subtle emphasis
- **Semi-Bold (600)** - Headings, card titles
- **Bold (700)** - Primary headings, prices

### Common Text Styles:
```dart
// Page Heading
GoogleFonts.poppins(
  fontSize: 28-32,
  fontWeight: FontWeight.w700,
  color: kEspresso,
)

// Card Title
GoogleFonts.poppins(
  fontSize: 15-16,
  fontWeight: FontWeight.w600,
  color: kEspresso,
)

// Body Text
GoogleFonts.poppins(
  fontSize: 14-15,
  fontWeight: FontWeight.w400,
  color: kMocha,
)

// Price
GoogleFonts.poppins(
  fontSize: 16-22,
  fontWeight: FontWeight.w700,
  color: kCoffeeBean,
)
```

---

## 🎯 Design Components

### Buttons

#### CoffeeButton Widget
Custom button component with 5 styles:

1. **Primary** - Solid coffee bean brown
2. **Secondary** - Caramel accent color
3. **Outline** - Coffee bean border with transparent background
4. **Text** - Simple text button
5. **Gradient** - Coffee bean to mocha gradient (recommended for CTAs)

**Usage:**
```dart
CoffeeButton(
  text: 'Add to Cart',
  onPressed: () {},
  style: CoffeeButtonStyle.gradient,
  icon: Icons.shopping_cart_outlined,
  width: double.infinity,
  height: 56,
)
```

**Features:**
- Loading state support
- Optional icon
- Rounded corners (16px border radius)
- Elevated shadows
- Consistent padding

### Cards

All cards follow this design pattern:
- **Background:** kFoam (foam white)
- **Border Radius:** 20px
- **Shadow:** Soft shadow with kEspresso at 6-8% opacity
- **Padding:** 16-20px
- **Margin:** 16px horizontal, 8px vertical

### Input Fields

**Design:**
- **Background:** kFoam (filled)
- **Border Radius:** 16px
- **Border:** kLatte (1.5px)
- **Focused Border:** kCoffeeBean (2.5px)
- **Label/Hint:** Poppins font with kMocha color
- **Icons:** kCoffeeBean color, positioned as prefix

---

## 📱 Screen Designs

### Authentication Screens (Login/Sign Up)

**Layout:**
- Clean, centered design on kCream background
- Circular coffee cup icon (100x100) with shadow
- Large welcome heading
- Subtitle with journey/adventure messaging
- Spacious input fields with icons
- Gradient CTA button
- Text links for navigation

**Key Elements:**
- Coffee/cafe icon in circle
- Poppins font throughout
- OR divider with subtle styling
- Rich text for "already have account" links

### Home Screen

**Layout:**
1. **App Bar:**
   - Coffee icon + "Coffee Shop" title centered
   - Badge icons for cart, orders, notifications
   - Admin panel (conditional)
   - Profile icon

2. **Welcome Header:**
   - Rounded bottom corners (30px)
   - Welcome greeting with coffee emoji
   - Subtitle tagline
   - Foam background with subtle shadow

3. **Products Grid:**
   - 2 columns
   - Modern product cards with shadows
   - Coffee accent elements

4. **FAB (Floating Action Button):**
   - "Contact Admin" with badge for unread messages
   - Coffee bean background
   - Extended style with icon + text

### Product Detail Screen

**Layout:**
- **Sliver App Bar** with hero image (300px)
- Gradient overlay on image
- Circular back button with foam background
- Rounded content section (30px top corners)
- Product name, price with coffee icon
- "About this brew" description section
- Quantity selector with rounded buttons
- Full-width gradient "Add to Cart" button

**Quantity Selector:**
- Cream background container
- Rounded buttons (12px)
- Coffee bean color for active states
- Large, bold quantity number display

### Cart Screen

**Layout:**
1. **Empty State:**
   - Large shopping bag icon
   - "Your cart is empty" message
   - Encouraging subtitle

2. **Cart Items:**
   - List of foam-colored cards
   - Coffee icon placeholder (60x60 rounded)
   - Item name, quantity, price
   - Delete button with red accent

3. **Price Breakdown Card:**
   - Subtotal, VAT, Total rows
   - Foam background with shadow
   - Divider between VAT and Total
   - Large, bold total price in coffee bean color

4. **Checkout Button:**
   - Gradient style
   - Payment icon
   - Full width, prominent placement

---

## 🎨 Design Patterns

### Shadows
```dart
BoxShadow(
  color: kEspresso.withOpacity(0.06-0.1),
  blurRadius: 8-12,
  offset: const Offset(0, 3-4),
)
```

### Border Radius
- **Small elements:** 12px
- **Cards/Containers:** 16-20px
- **Large sections:** 30px

### Spacing Scale
- **xs:** 4px
- **sm:** 8px
- **md:** 12-16px
- **lg:** 20-24px
- **xl:** 32px
- **xxl:** 48-60px

### Icons
- **Size:** 20-24px (standard), 48-100px (decorative)
- **Color:** kCoffeeBean for active, kLatte for inactive
- **Style:** Outlined versions preferred for modern look

---

## 🔧 Widgets Updated

### Core Screens:
✅ `login_screen.dart` - Modern coffee-themed authentication
✅ `signup_screen.dart` - Consistent with login design
✅ `home_screen.dart` - Complete redesign with coffee aesthetics
✅ `cart_screen.dart` - Modern cart UI with empty states
✅ `product_detail_screen.dart` - Sliver app bar with gradient overlay

### Widgets:
✅ `coffee_button.dart` - Custom button component (NEW)
✅ `product_card.dart` - Modern card with gradients and shadows
✅ `order_card.dart` - Enhanced order display with status badges
✅ `notification_icon.dart` - Coffee-themed badge icon

### Theme:
✅ `main.dart` - Complete theme system with coffee color palette

---

## 🚀 Key Features

1. **Consistent Design Language** - All screens follow the coffee theme
2. **Modern Material 3** - Using latest Flutter Material Design
3. **Responsive Layouts** - Works on various screen sizes
4. **Loading States** - Proper loading indicators throughout
5. **Empty States** - Helpful messages when no data available
6. **Error Handling** - User-friendly error displays
7. **Status Indicators** - Color-coded order statuses
8. **Interactive Elements** - Smooth animations and transitions

---

## 📝 Design Principles

1. **Warmth** - Coffee browns create a welcoming, cozy atmosphere
2. **Clarity** - Clean layouts with ample white space
3. **Consistency** - Unified design patterns across all screens
4. **Hierarchy** - Clear visual hierarchy guides user attention
5. **Accessibility** - Good contrast ratios and readable fonts
6. **Modern** - Contemporary design with rounded corners and shadows

---

## 🎯 Next Steps for Full Implementation

While the core screens have been redesigned, consider updating:
- Profile screen
- Admin panel screens
- Order history screen
- Payment screen
- Chat screens
- Notifications screen

All should follow the same design patterns established in this guide.

---

## 💡 Tips for Maintenance

1. Always use the color constants from `main.dart`
2. Use `CoffeeButton` for all CTAs
3. Follow the spacing scale for consistency
4. Use Poppins font for all text
5. Apply shadows to elevated elements
6. Keep border radius consistent (12-20px range)
7. Use coffee-related icons where appropriate
8. Maintain the 16px horizontal margin for cards

---

**Last Updated:** November 2025  
**Design System Version:** 1.0  
**Theme:** Modern Coffee Shop ☕
