import 'package:flutter_test/flutter_test.dart';

import 'package:garagem_central/app_state.dart';
import 'package:garagem_central/garagem_controller.dart';

void main() {
  test('garagem tem 12 vagas num nível só (6 por fileira, igual ao site)', () {
    final c = GaragemController();
    expect(c.vagas.length, 12);
    expect(c.stats.total, 12);
    expect(c.vagas.map((v) => v.code), containsAll(['A1', 'A6', 'B1', 'B6']));
    c.liberar();
    expect(c.stats.ocupadas, 0);
  });

  test('alertas do celular usam a mesma configuração da web', () {
    // a tela do celular lê e grava no AppState, igual à web: um bloco real,
    // limites por nível e o interruptor de ligar/desligar
    final app = AppState();
    expect(app.blocos.keys, ['Bloco U']);
    expect(app.blocos['Bloco U']!.ativo, isTrue);

    app.salvarLimite('Bloco U', NivelAlerta.simples, 5);
    app.salvarLimite('Bloco U', NivelAlerta.severo, 1);
    expect(app.nivelAtual('Bloco U', 8), isNull);
    expect(app.nivelAtual('Bloco U', 4), NivelAlerta.simples);
    expect(app.nivelAtual('Bloco U', 1), NivelAlerta.severo);

    app.alternarAlerta('Bloco U');
    expect(app.blocos['Bloco U']!.ativo, isFalse);
    expect(app.nivelAtual('Bloco U', 1), isNull, reason: 'desligado não dispara');
  });
}
