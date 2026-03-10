import 'package:gyms/features/subscribtions/data/data_sources/add_subscribtions_remote_data_source.dart';
import 'package:gyms/features/subscribtions/data/data_sources/subscribtions_remote_data_source.dart';

abstract class SubscribtionsRepo {
  Future<AllSubscribtionsResponse> fetchAllSubscribtions({String type = 'basic'});

  Future<AddSubscribtionsResponse> addSubscribtions(fromDate, subId);
}
