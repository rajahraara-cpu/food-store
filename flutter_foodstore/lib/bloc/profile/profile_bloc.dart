import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_foodstore/resource/model/customer_model.dart';
import 'package:flutter_foodstore/resource/remote/profile_remote_resource.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile_event.dart';
part 'profile_state.dart';
part 'profile_bloc.freezed.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRemoteResource profileRemoteResource;

  ProfileBloc(this.profileRemoteResource)
      : super(const ProfileState.initial()) {
    on<_LoadProfile>((event, emit) async {
      final result = await profileRemoteResource.fetchProfile();
      result.fold(
        (error) => emit(ProfileState.error(error)),
        (profile) => emit(ProfileState.loadedProfile(profile)),
      );
    });

    on<_UpdateProfile>((event, emit) async {
      final result = await profileRemoteResource.updateProfile(
        name: event.name,
        email: event.email,
        image: event.image,
        password: event.password,
        passwordConfirmation: event.passwordConfirmation,
      );
      result.fold(
        (error) {
          // Error validasi (422) berupa Map, error lain berupa String
          if (error is Map) {
            emit(ProfileState.failure(error: Map<String, dynamic>.from(error)));
          } else {
            emit(ProfileState.error(error.toString()));
          }
        },
        (message) => emit(ProfileState.updatedProfile(message)),
      );
    });
  }
}