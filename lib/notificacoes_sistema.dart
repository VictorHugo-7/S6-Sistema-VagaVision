import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'notificacoes.dart';

/// Mostra os avisos do app na central de notificações do celular (Android/iOS),
/// além do banner dentro do app.
///
/// São notificações **locais**: quem decide avisar é o próprio app, com o detector
/// e o mapa rodando. Não é push — com o app encerrado nada chega, porque isso
/// exigiria Firebase Cloud Messaging e o servidor empurrando a mensagem.
///
/// Na web e no desktop todas as chamadas são sem efeito.
class NotificacoesSistema {
  NotificacoesSistema._();

  static const _canal = AndroidNotificationChannel(
    'alertas_vagas',
    'Alertas de vagas',
    description: 'Avisos de vaga liberada e de bloco chegando no limite.',
    importance: Importance.high,
  );

  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _pronto = false;
  static int _id = 0;

  /// `true` se o aparelho aceitou mostrar notificações.
  static bool get pronto => _pronto;

  /// Prepara o canal e pede a permissão (Android 13+ e iOS). Chame uma vez, na abertura.
  static Future<void> iniciar() async {
    if (kIsWeb || !(defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS)) {
      return;
    }
    try {
      await _plugin.initialize(settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ));

      final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        await android.createNotificationChannel(_canal);
        // Android 13+ exige a permissão em tempo de execução; abaixo disso vem `true`
        _pronto = await android.requestNotificationsPermission() ?? false;
        return;
      }

      final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
      _pronto = await ios?.requestPermissions(alert: true, badge: true, sound: true) ?? false;
    } catch (e) {
      // sem notificação do sistema o app segue funcionando com o banner interno
      debugPrint('Notificações do sistema indisponíveis: $e');
      _pronto = false;
    }
  }

  /// Publica [n] na central do celular. Não faz nada se a permissão foi negada.
  static Future<void> mostrar(Notificacao n) async {
    if (!_pronto) return;
    try {
      await _plugin.show(
        id: _id++,
        title: n.titulo,
        body: n.mensagem,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _canal.id,
            _canal.name,
            channelDescription: _canal.description,
            importance: Importance.high,
            priority: n.tipo == TipoNotificacao.critico ? Priority.max : Priority.defaultPriority,
            color: _cor(n.tipo),
            styleInformation: BigTextStyleInformation(n.mensagem),
          ),
          iOS: const DarwinNotificationDetails(),
        ),
      );
    } catch (e) {
      debugPrint('Não foi possível mostrar a notificação: $e');
    }
  }

  /// Cor da faixa lateral no Android, igual à usada na tela de avisos.
  static Color? _cor(TipoNotificacao t) => switch (t) {
        TipoNotificacao.livre => const Color(0xFF287A18),
        TipoNotificacao.aviso => const Color(0xFFF08A24),
        TipoNotificacao.critico => const Color(0xFFD33F3F),
        TipoNotificacao.info => null,
      };
}
