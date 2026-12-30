import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_demo/model/product_model.dart';
import 'package:project_demo/repository/product_repo_impl.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late ProductRepoImpl repo;

  // Runs before EVERY test, so each test starts with a clean, empty database.
  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    repo = ProductRepoImpl(firestore: fakeFirestore);
  });

  group("test of ...", (){

  test('addProduct saves the product and gives it an id', () async {
    final product = ProductModel(
      id: '',
      name: 'Shoes',
      description: 'Running shoes',
      price: 50,
    );

    await repo.addProduct(product);

    // The repo sets the id on the model after saving.
    expect(product.id, isNotEmpty);

    // And the document really exists in the (fake) database.
    final saved = await fakeFirestore.collection('product').get();
    expect(saved.docs.length, 1);
    expect(saved.docs.first['name'], 'Shoes');
  });

  test('getAllProduct returns every product', () async {
    await repo.addProduct(
      ProductModel(
        id: '',
        name: 'Shoes',
        description: 'Running shoes',
        price: 50,
      ),
    );
    await repo.addProduct(
      ProductModel(
        id: '',
        name: 'Hat',
        description: 'Summer hat',
        price: 10,
      ),
    );

    final list = await repo.getAllProduct();

    expect(list.length, 2);
    expect(list.map((p) => p.name), containsAll(['Shoes', 'Hat']));
  });

  test('getAllProduct returns an empty list when there is nothing', () async {
    final list = await repo.getAllProduct();
    expect(list, isEmpty);
  });

  test('getProductById returns the matching product', () async {
    final product = ProductModel(
      id: '',
      name: 'Bag',
      description: 'Travel bag',
      price: 99,
    );
    await repo.addProduct(product); // this fills product.id

    final found = await repo.getProductById(product.id);

    expect(found, isA<ProductModel>());
    expect(found.name, 'Bag');
  });

  test('getProductById throws when the id does not exist', () async {
    // NOTE: this repo THROWS for a missing id (see product_repo_impl.dart).
    expect(
      () => repo.getProductById('does-not-exist'),
      throwsException,
    );
  });

  test('editProduct changes the saved values', () async {
    final product = ProductModel(
      id: '',
      name: 'Old name',
      description: 'Old description',
      price: 1,
    );
    await repo.addProduct(product);

    product.name = 'New name';
    product.price = 999;
    await repo.editProduct(product);

    final found = await repo.getProductById(product.id);
    expect(found.name, 'New name');
    expect(found.price, 999);
  });

  test('deleteProduct removes the product', () async {
    final product = ProductModel(
      id: '',
      name: 'Shoes',
      description: 'Running shoes',
      price: 50,
    );
    await repo.addProduct(product);

    await repo.deleteProduct(product.id);

    final list = await repo.getAllProduct();
    expect(list, isEmpty);
  });
});
}