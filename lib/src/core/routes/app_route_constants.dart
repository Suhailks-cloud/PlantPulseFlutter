class RouteNames {
  static const splash = 'splash';
  static const login = 'login';
  static const register = 'register';
  static const forgotPassword = 'forgotPassword';
  static const verifyOtp = 'verifyOtp';
  static const resetPassword = 'resetPassword';
  static const changePassword = 'changePassword';
  static const dashboard = 'dashboard';
  static const garden = 'garden';
  static const gardenCalendar = 'gardenCalendar';
  static const careSchedule = 'careSchedule';
  static const userPlantDetail = 'userPlantDetail';
  static const identifyPlant = 'identifyPlant';
  static const identifyResult = 'identifyResult';
  static const plantProfile = 'plantProfile';
  static const marketplaceHome = 'marketplaceHome';
  static const listingDetail = 'listingDetail';
  static const createListing = 'createListing';
  static const editListing = 'editListing';
  static const inbox = 'inbox';
  static const conversation = 'conversation';
  static const contactSeller = 'contactSeller';
}

class RoutePaths {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const verifyOtp = '/verify-otp';
  static const resetPassword = '/reset-password';
  static const changePassword = '/settings/change-password';
  static const dashboard = '/dashboard';
  static const garden = '/garden';
  static const gardenCalendar = '/garden/calendar';
  static const careSchedule = '/garden/care-schedule';
  static const userPlantDetail = '/garden/plant/:plantId';
  static const identifyPlant = '/plants/identify';
  static const identifyResult = '/plants/identify/result/:resultId';
  static const plantProfile = '/plants/profile/:plantId';
  static const marketplaceHome = '/marketplace';
  static const listingDetail = '/marketplace/listing/:listingId';
  static const createListing = '/marketplace/create';
  static const editListing = '/marketplace/edit/:listingId';
  static const inbox = '/marketplace/inbox';
  static const conversation = '/marketplace/conversation/:conversationId';
  static const contactSeller = '/marketplace/contact/:listingId';

  static String userPlantDetailLocation(String plantId) =>
      '/garden/plant/$plantId';
  static String identifyResultLocation(String resultId) =>
      '/plants/identify/result/$resultId';
  static String plantProfileLocation(String plantId) =>
      '/plants/profile/$plantId';
  static String listingDetailLocation(String listingId) =>
      '/marketplace/listing/$listingId';
  static String editListingLocation(String listingId) =>
      '/marketplace/edit/$listingId';
  static String conversationLocation(String conversationId) =>
      '/marketplace/conversation/$conversationId';
  static String contactSellerLocation(String listingId) =>
      '/marketplace/contact/$listingId';
}
