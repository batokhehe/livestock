import 'package:livestock/core/data/model/animal_class_model.dart';
import 'package:livestock/core/data/model/animal_group_model.dart';
import 'package:livestock/core/data/model/animal_profile_model.dart';
import 'package:livestock/core/data/model/city_model.dart';
import 'package:livestock/core/data/model/customer_model.dart';
import 'package:livestock/core/data/model/district_model.dart';
import 'package:livestock/core/data/model/farm_area_model.dart';
import 'package:livestock/core/data/model/farm_location_model.dart';
import 'package:livestock/core/data/model/feed_medicine_model.dart';
import 'package:livestock/core/data/model/province_model.dart';
import 'package:livestock/core/data/model/shipping_cost_model.dart';
import 'package:livestock/core/data/model/supplier_model.dart';
import 'package:livestock/core/data/model/equipment_model.dart';

import '../../../features/dispatch/data/model/sales_order_dispatch_model.dart';
import '../api/master_api.dart';
import '../model/base_response.dart';
import '../model/village_model.dart';

class MasterRepository {
  final MasterApi api;

  MasterRepository(this.api);

  Future<List<FarmLocation>> getFarmLocations() async {
    final res = await api.getFarmLocations();
    return res.data;
  }

  Future<BaseResponse<FarmLocation>> getFarmLocationsPaginated({
    int page = 1,
    int perPage = 10,
    String? search,
  }) async {
    return await api.getFarmLocations(
      page: page,
      perPage: perPage,
      search: search,
    );
  }

  Future<List<FarmArea>> getFarmAreas({int? farmLocationId}) async {
    final res = await api.getFarmAreas(farmLocationId: farmLocationId);
    return res.data;
  }

  Future<BaseResponse<FarmArea>> getFarmAreasPaginated({
    int? farmLocationId,
    int page = 1,
    int perPage = 10,
    String? search,
  }) async {
    return await api.getFarmAreas(
      farmLocationId: farmLocationId,
      page: page,
      perPage: perPage,
      search: search,
    );
  }

  Future<List<Customer>> getCustomers() async {
    final res = await api.getCustomers();
    return res.data;
  }

  Future<BaseResponse<Customer>> getCustomersPaginated({
    int page = 1,
    int perPage = 10,
    String? search,
    String? status,
  }) async {
    return await api.getCustomers(
      page: page,
      perPage: perPage,
      search: search,
      status: status,
    );
  }

  Future<Customer> createCustomer(Map<String, dynamic> data) async {
    return await api.createCustomer(data);
  }

  Future<BaseResponse<AnimalProfile>> getAnimals(
    int? animalClassPriceId, {
    String? search,
    String? status,
    String? available,
    int? farmLocationId,
    int? farmAreaId,
    required int page,
    required int perPage,
  }) async {
    return await api.getAnimals(
      animalClassPriceId,
      search: search,
      status: status,
      available: available,
      farmLocationId: farmLocationId,
      farmAreaId: farmAreaId,
      page: page,
      perPage: perPage,
    );
  }

  Future<List<Province>> getProvinces() async {
    return await api.getProvinces();
  }

  Future<List<City>> getCities(String param) async {
    return await api.getCities(param);
  }

  Future<List<District>> getDistricts(String param) async {
    return await api.getDistricts(param);
  }

  Future<List<Village>> getVillages(String param) async {
    return await api.getVillages(param);
  }

  Future<List<FeedMedicine>> getFeedMedicines() async {
    final res = await api.getFeedMedicines(page: 1, perPage: 1000);
    return res.data;
  }

  Future<BaseResponse<FeedMedicine>> getFeedMedicinesPaginated({
    int page = 1,
    int perPage = 10,
    String? search,
    String? feedType,
    String? sortBy,
    String? sortDir,
  }) async {
    return await api.getFeedMedicines(
      page: page,
      perPage: perPage,
      search: search,
      feedType: feedType,
      sortBy: sortBy,
      sortDir: sortDir,
    );
  }

  Future<FeedMedicine> createFeedMedicine(Map<String, dynamic> data) async {
    return await api.createFeedMedicine(data);
  }

  Future<List<AnimalGroup>> getAnimalGroups() async {
    final res = await api.getAnimalGroups(page: 1, perPage: 1000);
    return res.data;
  }

  Future<BaseResponse<AnimalGroup>> getAnimalGroupsPaginated({
    int page = 1,
    int perPage = 10,
    String? search,
  }) async {
    return await api.getAnimalGroups(
      page: page,
      perPage: perPage,
      search: search,
    );
  }

  Future<List<Supplier>> getSuppliers({String? type}) async {
    final res = await api.getSuppliers(type: type, page: 1, perPage: 1000);
    return res.data;
  }

  Future<BaseResponse<Supplier>> getSuppliersPaginated({
    String? type,
    int page = 1,
    int perPage = 10,
    String? search,
  }) async {
    return await api.getSuppliers(
      type: type,
      page: page,
      perPage: perPage,
      search: search,
    );
  }

  Future<Supplier> createSupplier(Map<String, dynamic> data) async {
    return await api.createSupplier(data);
  }

  Future<AnimalProfile> getAnimalDetail(String id) async {
    final res = await api.getAnimalDetail(id);
    return res.data;
  }

  Future<BaseResponse<AnimalClass>> getAnimalClass({
    String? search,
    String? status,
    String? available,
    int? farmLocationId,
    int? farmAreaId,
    required int page,
    required int perPage,
  }) async {
    return await api.getAnimalClasses(
      search: search,
      status: status,
      available: available,
      farmLocationId: farmLocationId,
      farmAreaId: farmAreaId,
      page: page,
      perPage: perPage,
    );
  }

  Future<List<SalesOrderDispatch>> getSoDispatch(
    String paymentStatus,
    String search,
  ) async {
    final res = await api.getSoDispatch(paymentStatus, search);
    return res.data;
  }

  Future<List<ShippingCost>> getShippingCosts({
    String? cityId,
    int? farmLocationId,
  }) async {
    final res = await api.getShippingCost(
      cityId: cityId,
      farmLocationId: farmLocationId,
    );
    return res.data;
  }

  Future<BaseResponse<Equipment>> getEquipmentsPaginated({
    int page = 1,
    int perPage = 10,
    String? search,
  }) async {
    return await api.getEquipments(
      page: page,
      perPage: perPage,
      search: search,
    );
  }

  Future<void> updateAnimalProfile(
    String id,
    Map<String, dynamic> payload,
  ) async {
    await api.updateAnimalProfile(id, payload);
  }
}
