import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class ImageUploadService {
  final FirebaseStorage _storage;
  final ImagePicker _picker;

  ImageUploadService({
    FirebaseStorage? storage,
    ImagePicker? picker,
  })  : _storage = storage ?? FirebaseStorage.instance,
        _picker = picker ?? ImagePicker();

  /// Seleciona imagem da galeria
  Future<XFile?> pickImageFromGallery() async {
    try {
      return await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );
    } catch (e) {
      throw Exception('Erro ao selecionar imagem: $e');
    }
  }

  /// Seleciona imagem da câmera
  Future<XFile?> pickImageFromCamera() async {
    try {
      return await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );
    } catch (e) {
      throw Exception('Erro ao tirar foto: $e');
    }
  }

  /// Faz upload da imagem para o Firebase Storage
  Future<String> uploadProductImage({
    required File imageFile,
    required String companyId,
    String? productId,
  }) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = productId != null
          ? '$productId.jpg'
          : '${timestamp}_${imageFile.path.split('/').last}';
      
      final path = 'products/$companyId/$fileName';
      final ref = _storage.ref().child(path);

      final uploadTask = ref.putFile(
        imageFile,
        SettableMetadata(
          contentType: 'image/jpeg',
          customMetadata: {
            'uploadedAt': DateTime.now().toIso8601String(),
          },
        ),
      );

      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      throw Exception('Erro ao fazer upload da imagem: $e');
    }
  }

  /// Deleta imagem do Firebase Storage
  Future<void> deleteProductImage(String imageUrl) async {
    try {
      if (imageUrl.isEmpty || !imageUrl.contains('firebase')) {
        return; // URL placeholder, não precisa deletar
      }

      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      // Ignora erro se a imagem já foi deletada ou não existe
      // Aviso: erro ao deletar imagem: $e
    }
  }

  /// Mostra dialog para escolher origem da imagem
  Future<XFile?> showImageSourceDialog() async {
    // Este método deve ser chamado com um BuildContext
    // Por simplicidade, retornamos apenas da galeria
    return await pickImageFromGallery();
  }
}
