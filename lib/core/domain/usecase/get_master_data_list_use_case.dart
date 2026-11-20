import 'package:livestock/core/data/model/animal_class_model.dart';
import 'package:livestock/core/data/model/animal_group_model.dart';
import 'package:livestock/core/data/model/animal_profile_model.dart';
import 'package:livestock/core/data/model/customer_model.dart';
import 'package:livestock/core/data/model/district_model.dart';
import 'package:livestock/core/data/model/farm_area_model.dart';
import 'package:livestock/core/data/model/farm_location_model.dart';
import 'package:livestock/core/data/model/feed_medicine_model.dart';
import 'package:livestock/core/data/model/province_model.dart';
import 'package:livestock/core/data/model/village_model.dart';
import 'package:livestock/core/data/repository/master_repository.dart';

import '../../../features/dispatch/data/model/sales_order_dispatch_model.dart';
import '../../data/model/base_response.dart';
import '../../data/model/city_model.dart';
import '../../data/model/supplier_model.dart';
import '../../data/model/equipment_model.dart';

class GetMasterDataListUseCase {
  final MasterRepository repository;

  GetMasterDataListUseCase(this.repository);

  Future<List<FarmLocation>> callFarmLocations() {
    return repository.getFarmLocations();
  }

  Future<BaseResponse<FarmLocation>> callFarmLocationsPaginated({
    int page = 1,
    int perPage = 10,
    String? search,
  }) {
    return repository.getFarmLocationsPaginated(
      page: page,
      perPage: perPage,
      search: search,
    );
  }

  Future<List<FarmArea>> callFarmAreas({int? farmLocationId}) {
    return repository.getFarmAreas(farmLocationId: farmLocationId);
  }

  Future<BaseResponse<FarmArea>> callFarmAreasPaginated({
    int? farmLocationId,
    int page = 1,
    int perPage = 10,
    String? search,
  }) {
    return repository.getFarmAreasPaginated(
      farmLocationId: farmLocationId,
      page: page,
      perPage: perPage,
      search: search,
    );
  }

  Future<List<Customer>> callCustomer() {
    return repository.getCustomers();
  }

  Future<BaseResponse<Customer>> callCustomerPaginated({
    int page = 1,
    int perPage = 10,
    String? search,
    String? status,
  }) {
    return repository.getCustomersPaginated(
      page: page,
      perPage: perPage,
      search: search,
      status: status,
    );
  }

  Future<Customer> createCustomer(Map<String, dynamic> data) {
    return repository.createCustomer(data);
  }

  Future<BaseResponse<AnimalProfile>> callAnimals({
    int? animalClassPriceId,
    String? search,
    String? status,
    String? available,
    int? farmLocationId,
    int? farmAreaId,
    required int page,
    required int perPage,
  }) {
    return repository.getAnimals(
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

  Future<List<Province>> callProvinces() {
    return repository.getProvinces();
  }

  Future<List<City>> callCity(String param) {
    return repository.getCities(param);
  }

  Future<List<District>> callDistrict(String param) {
    return repository.getDistricts(param);
  }

  Future<List<Village>> callVillages(String param) {
    return repository.getVillages(param);
  }

  Future<List<FeedMedicine>> callFeedMedicines() {
    return repository.getFeedMedicines();
  }

  Future<BaseResponse<FeedMedicine>> callFeedMedicinesPaginated({
    int page = 1,
    int perPage = 10,
    String? search,
    String? feedType,
    String? sortBy,
    String? sortDir,
  }) {
    return repository.getFeedMedicinesPaginated(
      page: page,
      perPage: perPage,
      search: search,
      feedType: feedType,
      sortBy: sortBy,
      sortDir: sortDir,
    );
  }

  Future<FeedMedicine> createFeedMedicine(Map<String, dynamic> data) {
    return repository.createFeedMedicine(data);
  }

  Future<List<AnimalGroup>> callAnimalGroups() {
    return repository.getAnimalGroups();
  }

  Future<BaseResponse<AnimalGroup>> callAnimalGroupsPaginated({
    int page = 1,
    int perPage = 10,
    String? search,
  }) {
    return repository.getAnimalGroupsPaginated(
      page: page,
      perPage: perPage,
      search: search,
    );
  }

  Future<List<Supplier>> callSuppliers({String? type}) {
    return repository.getSuppliers(type: type);
  }

  Future<BaseResponse<Supplier>> callSuppliersPaginated({
    String? type,
    int page = 1,
    int perPage = 10,
    String? search,
  }) {
    return repository.getSuppliersPaginated(
      type: type,
      page: page,
      perPage: perPage,
      search: search,
    );
  }

  Future<Supplier> createSupplier(Map<String, dynamic> data) {
    return repository.createSupplier(data);
  }

  Future<AnimalProfile> callAnimalDetail(String id) {
    return repository.getAnimalDetail(id);
  }

  Future<BaseResponse<AnimalClass>> callAnimalClass({
    String? search,
    String? status,
    String? available,
    int? farmLocationId,
    int? farmAreaId,
    required int page,
    required int perPage,
  }) {
    return repository.getAnimalClass(
      search: search,
      status: status,
      available: available,
      farmLocationId: farmLocationId,
      farmAreaId: farmAreaId,
      page: page,
      perPage: perPage,
    );
  }

  Future<List<SalesOrderDispatch>> callSoDispatch(
    String paymentStatus,
    String search,
  ) {
    return repository.getSoDispatch(paymentStatus, search);
  }

  Future<BaseResponse<Equipment>> callEquipmentsPaginated({
    int page = 1,
    int perPage = 10,
    String? search,
  }) {
    return repository.getEquipmentsPaginated(
      page: page,
      perPage: perPage,
      search: search,
    );
  }
}
