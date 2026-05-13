import 'package:appwrite/appwrite.dart';

class AppwriteService {
  static final AppwriteService _instance = AppwriteService._internal();
  factory AppwriteService() => _instance;
  AppwriteService._internal();

  late Client client;
  late Account account;
  late Databases databases;
  late Realtime realtime;
  late Functions functions;
  late Messaging messaging;

  void init(String endpoint, String projectId) {
    client = Client()
        .setEndpoint(endpoint)
        .setProject(projectId)
        .setSelfSigned(); // remove for production
    account = Account(client);
    databases = Databases(client);
    realtime = Realtime(client);
    functions = Functions(client);
    messaging = Messaging(client);
  }
}