import 'package:get_storage/get_storage.dart';

class Utils{

  static Future<bool> isLogin()async{
    final box = GetStorage();
    final accessToken = box.read('access');
    print('access token is: $accessToken');
    print('login status: ${box.read('access')!=null}');
    return await box.read('access')!=null;


}

}