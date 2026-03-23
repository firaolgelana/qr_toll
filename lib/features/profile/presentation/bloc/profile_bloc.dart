import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_toll/features/profile/domain/entities/user_profile.dart';
import '../../domain/usecases/get_profile_usecase.dart';
import '../../domain/usecases/update_profile_usecase.dart';
import '../../domain/usecases/set_credentials_usecase.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final GetProfileUsecase _getProfileUseCase;
  final UpdateProfileUsecase _updateProfileUseCase;
  final SetCredentialsUseCase _setCredentialsUseCase;

  ProfileBloc({
    required GetProfileUsecase getProfileUseCase,
    required UpdateProfileUsecase updateProfileUseCase,
    required SetCredentialsUseCase setCredentialsUseCase,
  })  : _getProfileUseCase = getProfileUseCase,
        _updateProfileUseCase = updateProfileUseCase,
        _setCredentialsUseCase = setCredentialsUseCase,
        super(ProfileInitial()) {
    
    on<FetchProfile>(_onFetchProfile);
    on<UpdateProfile>(_onUpdateProfile);
    on<SetProfileCredentials>(_onSetProfileCredentials);
  }

  Future<void> _onFetchProfile(FetchProfile event, Emitter<ProfileState> emit) async {
    emit(ProfileLoading());
    final result = await _getProfileUseCase();

    result.fold(
      (failure) => emit(ProfileError(failure.message)),
      (profile) => emit(ProfileLoaded(profile)),
    );
  }

Future<void> _onUpdateProfile(UpdateProfile event, Emitter<ProfileState> emit) async {
  // 1. We need the existing profile to get the User ID and keep fields that aren't changing
  // We check if the current state is Loaded or UpdateSuccess
  if (state is ProfileLoaded || state is ProfileUpdateSuccess) {
    final currentProfile = (state is ProfileLoaded) 
        ? (state as ProfileLoaded).profile 
        : (state as ProfileUpdateSuccess).profile;

    emit(ProfileLoading());

    // 2. Create the UserProfile object to pass to the UseCase
    // We use the ID from the current profile and updated fields from the event
    final updatedProfile = UserProfile(
      id: currentProfile.id, // Crucial: ID stays the same
      fullName: event.fullName ?? currentProfile.fullName,
      vehiclePlateNumber: event.vehiclePlate ?? currentProfile.vehiclePlateNumber,
      vehicleClass: event.vehicleClass ?? currentProfile.vehicleClass,
      username: currentProfile.username, // Keeping existing username
      createdAt: currentProfile.createdAt,
    );

    // 3. Call the UseCase with the entity direct
    final result = await _updateProfileUseCase(updatedProfile);

    result.fold(
      (failure) => emit(ProfileError(failure.message)),
      (profile) => emit(ProfileUpdateSuccess(profile)),
    );
  } else {
    emit(const ProfileError("Cannot update profile: No profile data found."));
  }
}

  Future<void> _onSetProfileCredentials(
    SetProfileCredentials event, 
    Emitter<ProfileState> emit
  ) async {
    emit(ProfileLoading());
    final result = await _setCredentialsUseCase(event.username, event.password);

    result.fold(
      (failure) => emit(ProfileError(failure.message)),
      (_) {
        // After setting credentials, we refresh the profile to show the new username
        add(FetchProfile());
      },
    );
  }
}