import '../Classes/clinic_service.dart';
import '../Classes/service_category.dart';
import '../Classes/special_offer.dart';

/// بيانات العرض في الشاشة الرئيسية (قيم تجريبية من التصميم).

const List<ClinicService> sampleServices = [
  ClinicService(
    name: 'Teeth Whitening',
    price: 250,
    image: 'assets/images/TeethWhitening.jpg',
  ),
  ClinicService(
    name: 'Dental Cleaning',
    price: 80,
    image: 'assets/images/TeethClean.jpg',
  ),
  ClinicService(
    name: 'Dental Checkup',
    price: 100,
    image: 'assets/images/Teethcheckup.jpg',
  ),
  ClinicService(
    name: 'Tooth Extraction',
    price: 95,
    image: 'assets/images/DentalExtraction.jpg',
  ),
];

const List<ServiceCategory> sampleCategories = [
  ServiceCategory(label: 'Whitening', image: 'assets/images/whitening.png'),
  ServiceCategory(label: 'Implants', image: 'assets/images/implants.png'),
  ServiceCategory(label: 'Braces', image: 'assets/images/braces.png'),
  ServiceCategory(label: 'Offers', image: 'assets/images/offers.png'),
];

const List<SpecialOffer> sampleOffers = [
  SpecialOffer(
    tag: 'Special deal',
    title: '25% OFF',
    details: 'Hollywood Smile • 500 LD',
    image: 'assets/images/photo.png',
  ),
  SpecialOffer(
    tag: 'Special Offer',
    title: '30% OFF',
    details: 'Special Offer For Kids Dental Examination • 50 LD',
    image: 'assets/images/pexels-mm-dental-56682202-8260438.jpg',
  ),
  SpecialOffer(
    tag: 'Special Offer',
    title: '20% OFF',
    details: 'Bright Smile Package • 350 LD',
    image: 'assets/images/pexels-shiny-diamond-3762441.jpg',
  ),
];
