import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'app_route_constants.dart';

extension AppNavigation on BuildContext {
  void goToDashboard() => goNamed(RouteNames.dashboard);
  void goToGarden() => goNamed(RouteNames.garden);
  void goToGardenCalendar() => goNamed(RouteNames.gardenCalendar);
  void goToCareSchedule() => goNamed(RouteNames.careSchedule);
  void goToUserPlantDetail(String plantId) => goNamed(RouteNames.userPlantDetail, pathParameters: {'plantId': plantId});
  void goToIdentifyPlant() => goNamed(RouteNames.identifyPlant);
  void goToIdentifyResult(String resultId) => goNamed(RouteNames.identifyResult, pathParameters: {'resultId': resultId});
  void goToPlantProfile(String plantId) => goNamed(RouteNames.plantProfile, pathParameters: {'plantId': plantId});
  void goToMarketplace() => goNamed(RouteNames.marketplaceHome);
  void goToListingDetail(String listingId) => goNamed(RouteNames.listingDetail, pathParameters: {'listingId': listingId});
  void goToCreateListing() => goNamed(RouteNames.createListing);
  void goToEditListing(String listingId) => goNamed(RouteNames.editListing, pathParameters: {'listingId': listingId});
  void goToInbox() => goNamed(RouteNames.inbox);
  void goToConversation(String conversationId) => goNamed(RouteNames.conversation, pathParameters: {'conversationId': conversationId});
  void goToContactSeller(String listingId) => goNamed(RouteNames.contactSeller, pathParameters: {'listingId': listingId});
}
