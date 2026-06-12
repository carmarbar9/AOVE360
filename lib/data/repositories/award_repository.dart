import 'dart:typed_data';

import 'package:aove360/data/dao/award_dao.dart';
import 'package:aove360/data/models/entities/award_model.dart';
import 'package:aove360/data/network/base_result.dart';

class AwardRepository {
  AwardRepository({AwardDao? awardDao}) : _awardDao = awardDao;

  AwardDao? _awardDao;

  AwardDao get _awards => _awardDao ??= AwardDao();

  Future<BaseResult<List<AwardModel>>> getAwards() {
    return _awards.getAwards();
  }

  Future<BaseResult<AwardModel>> createAward({
    required String title,
    required String description,
    required int year,
    required Uint8List awardImageBytes,
    required String awardImageFileName,
    required Uint8List productImageBytes,
    required String productImageFileName,
  }) {
    return _awards.createAward(
      title: title,
      description: description,
      year: year,
      awardImageBytes: awardImageBytes,
      awardImageFileName: awardImageFileName,
      productImageBytes: productImageBytes,
      productImageFileName: productImageFileName,
    );
  }

  Future<BaseResult<AwardModel>> updateAward({
    required AwardModel award,
    required String title,
    required String description,
    required int year,
    Uint8List? awardImageBytes,
    String? awardImageFileName,
    Uint8List? productImageBytes,
    String? productImageFileName,
  }) {
    return _awards.updateAward(
      award: award,
      title: title,
      description: description,
      year: year,
      awardImageBytes: awardImageBytes,
      awardImageFileName: awardImageFileName,
      productImageBytes: productImageBytes,
      productImageFileName: productImageFileName,
    );
  }

  Future<BaseResult<void>> deleteAward(AwardModel award) {
    return _awards.deleteAward(award);
  }
}
