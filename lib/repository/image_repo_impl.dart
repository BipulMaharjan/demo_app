import 'package:project_demo/repository/image_repo.dart';
import 'package:cloudinary_public/cloudinary_public.dart';

class ImageRepoImpl implements ImageRepo {
  final cloudinary = CloudinaryPublic(
    "ebsrkxr1", // replace with yours cloud name
    "project_demo", // replace with yours unsigned present
    cache: false,
  );

  @override
  Future<String> uploadImage(
    String filePath, {
    String folder = 'products',
  }) async {
    final response = await cloudinary.uploadFile(
      CloudinaryFile.fromFile(
        filePath,
        resourceType: CloudinaryResourceType.Image,
        folder: folder,
      ),
    );
    return response.secureUrl;
  }
}
