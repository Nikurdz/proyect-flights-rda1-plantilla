import 'package:ram_alliance_app/core/auth/token_store.dart';

/// Plataforma sin almacén conocido: memoria.
TokenStore createTokenStore() => MemoryTokenStore();
