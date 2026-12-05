import 'dart:typed_data';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../utils/app_feedback.dart';
import '../../../../utils/app_nav.dart';
import '../../../data/models/property.dart';
import '../../../data/repositories/repositories.dart';
import '../../../data/services/session_service.dart';
import '../../../widgets/celebration.dart';
import '../../profile/controllers/profile_controller.dart';

class PickedPhoto {
  final XFile file;
  final Uint8List bytes;
  const PickedPhoto(this.file, this.bytes);
  String get extension => file.name.contains('.') ? file.name.split('.').last : 'jpg';
}

enum CreateStep { photos, details, location, pricing }

class CreateController extends GetxController {
  final PropertyRepository properties;
  final SessionService session;
  CreateController({required this.properties, required this.session});

  static const minPhotos = 4; // enforced by a database check
  static const maxPhotos = 10;
  static const types = ['apartment', 'house', 'villa', 'studio', 'loft', 'condo', 'guest_house', 'bungalow', 'cottage', 'room', 'penthouse', 'cabin'];
  static const amenityOptions = ['wifi', 'air_conditioning', 'kitchen', 'parking', 'pool', 'tv', 'washer', 'workspace', 'hot_water', 'generator', 'security', 'balcony'];
  static const currencies = ['XOF', 'XAF', 'USD', 'EUR'];

  final step = CreateStep.photos.obs;
  final photos = <PickedPhoto>[].obs;
  final type = 'apartment'.obs;
  final guests = 2.obs;
  final bedrooms = 1.obs;
  final bathrooms = 1.obs;
  final amenities = <String>{}.obs;
  final currency = 'XOF'.obs;
  final publishing = false.obs;
  final progress = 0.0.obs;
  final _picker = ImagePicker();

  final title = TextEditingController();
  final description = TextEditingController();
  final city = TextEditingController();
  final country = TextEditingController();
  final address = TextEditingController();
  final price = TextEditingController();
  final cleaningFee = TextEditingController();
  final serviceFee = TextEditingController();
  final _textTick = 0.obs; // bumps on any text change so step validation stays reactive

  List<TextEditingController> get _texts => [title, description, city, country, address, price, cleaningFee, serviceFee];

  @override
  void onInit() {
    super.onInit();
    for (final t in _texts) {
      t.addListener(() => _textTick.value++);
    }
  }

  @override
  void onClose() {
    for (final t in _texts) {
      t.dispose();
    }
    super.onClose();
  }

  double _num(TextEditingController c) => double.tryParse(c.text.replaceAll(' ', '').replaceAll(',', '.')) ?? 0;

  /// Reactive: reads [step], [photos] and [_textTick].
  bool get canContinue {
    _textTick.value;
    return switch (step.value) {
      CreateStep.photos => photos.length >= minPhotos,
      CreateStep.details => title.text.trim().length >= 5 && description.text.trim().length >= 20,
      CreateStep.location => city.text.trim().length >= 2 && country.text.trim().length >= 2,
      CreateStep.pricing => _num(price) > 0 && !publishing.value,
    };
  }

  String get stepTitle => switch (step.value) {
        CreateStep.photos => 'New listing',
        CreateStep.details => 'Details',
        CreateStep.location => 'Location',
        CreateStep.pricing => 'Pricing',
      };

  bool get isLast => step.value == CreateStep.pricing;

  Future<void> addPhotos() async {
    try {
      final room = maxPhotos - photos.length;
      if (room <= 0) return AppFeedback.info('You can add up to $maxPhotos photos.');
      final files = await _picker.pickMultiImage(maxWidth: 1600, imageQuality: 82, limit: room);
      for (final f in files.take(room)) {
        photos.add(PickedPhoto(f, await f.readAsBytes()));
      }
    } catch (e) {
      AppFeedback.error(e, fallback: "Couldn't open your photos.");
    }
  }

  void removePhoto(int i) => photos.removeAt(i);
  void toggleAmenity(String a) => amenities.contains(a) ? amenities.remove(a) : amenities.add(a);

  void next() {
    if (!canContinue) return;
    if (isLast) {
      publish();
    } else {
      step.value = CreateStep.values[step.value.index + 1];
    }
  }

  void back() {
    if (step.value == CreateStep.photos) {
      _confirmDiscard();
    } else {
      step.value = CreateStep.values[step.value.index - 1];
    }
  }

  Future<void> _confirmDiscard() async {
    if (photos.isEmpty && title.text.isEmpty) return AppNav.back();
    final ok = await AppFeedback.confirm(title: 'Discard listing?', message: "If you leave, your edits won't be saved.", confirmLabel: 'Discard', destructive: true);
    if (ok) AppNav.back();
  }

  Future<void> publish() async {
    final me = session.me;
    final authId = session.authId;
    if (me == null || authId == null || publishing.value) return;
    publishing.value = true;
    progress.value = 0;
    try {
      final urls = <String>[];
      for (var i = 0; i < photos.length; i++) {
        urls.add(await properties.uploadImage(authId, photos[i].bytes, photos[i].extension));
        progress.value = (i + 1) / (photos.length + 1);
      }
      await properties.create({
        'host_id': me.id,
        'title': title.text.trim(),
        'description': description.text.trim(),
        'price_per_night': _num(price),
        'currency': currency.value,
        'location': PropertyLocation(city: city.text.trim(), country: country.text.trim(), address: address.text.trim()).toJson(),
        'images': urls,
        'property_type': type.value,
        'max_guests': guests.value,
        'bedrooms': bedrooms.value,
        'bathrooms': bathrooms.value,
        'amenities': amenities.toList(),
        'cleaning_fee': _num(cleaningFee),
        'service_fee': _num(serviceFee),
        'status': 'pending',
      });
      progress.value = 1;
      if (Get.isRegistered<ProfileController>()) Get.find<ProfileController>().load();
      AppNav.back(); // leave the flow, then celebrate on top of the app
      await Celebration.show(title: 'Listing submitted!', subtitle: "We're reviewing it. It goes live as soon as it's approved.");
    } catch (e) {
      AppFeedback.error(e, fallback: "Couldn't publish your listing. Please try again.");
    } finally {
      if (!isClosed) publishing.value = false;
    }
  }
}
