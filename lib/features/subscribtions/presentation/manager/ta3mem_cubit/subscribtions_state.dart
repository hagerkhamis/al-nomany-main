part of 'subscribtions_cubit.dart';


abstract class SubscribtionsState {
 const  SubscribtionsState();
  List<Object> get props => [];
}

class SubscribtionsInitial extends SubscribtionsState {}

class FetchLoading extends SubscribtionsState {
  const FetchLoading();
}

class FetchSuccessful extends SubscribtionsState {
  final AllSubscribtionsList? data;
  final String? message;

  const FetchSuccessful(this.data, {this.message});
  
  @override
  List<Object> get props => [
        if (data != null) ...data!,
        if (message != null) message!,
      ];
}

class FetchFailed extends SubscribtionsState {
  final String message;
  const FetchFailed(this.message);
}
