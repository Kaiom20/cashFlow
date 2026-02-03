import 'package:flutter/material.dart';

enum TipoTransacao { entrada, saida }

enum Motivo { mesada, salario, mercado, delivery, outros }

class Transacao {
  final String id;
  final double valor;
  final String descricao;
  final TipoTransacao tipo;
  final Motivo motivo;
  final DateTime data;

  Transacao({
    required this.id,
    required this.valor,
    required this.descricao,
    required this.tipo,
    required this.motivo,
    required this.data,
  });
}

void main() {
  runApp(const MinhasFinancasApp());
}

class MinhasFinancasApp extends StatelessWidget {
  const MinhasFinancasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Transacao> _transacoes = [];

  final _descricaoController = TextEditingController();
  final _valorController = TextEditingController();

  TipoTransacao _tipoSelecionado = TipoTransacao.saida;
  Motivo _motivoSelecionado = Motivo.outros;

  void _salvarTransacao() {
    final descricao = _descricaoController.text;
    final valor = double.tryParse(_valorController.text) ?? 0.0;

    if (descricao.isEmpty || valor <= 0) return;

    final novaTransacao = Transacao(
      id: DateTime.now().toString(), 
      descricao: descricao,
      valor: valor,
      tipo: _tipoSelecionado,
      motivo: _motivoSelecionado,
      data: DateTime.now(), 
    );

    setState(() {
      _transacoes.add(novaTransacao);
    });

    
    _descricaoController.clear();
    _valorController.clear();
    Navigator.pop(context);
  }

  void _abrirFormulario(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, 
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom, 
            top: 20, left: 20, right: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Nova Transação', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              
              // Seletor de Tipo (Entrada/Saída)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Saída'),
                  Radio<TipoTransacao>(
                    value: TipoTransacao.saida,
                    groupValue: _tipoSelecionado,
                    onChanged: (val) => setState(() => _tipoSelecionado = val!),
                  ),
                  const Text('Entrada'),
                  Radio<TipoTransacao>(
                    value: TipoTransacao.entrada,
                    groupValue: _tipoSelecionado,
                    onChanged: (val) => setState(() => _tipoSelecionado = val!),
                  ),
                ],
              ),

              TextField(
                controller: _descricaoController,
                decoration: const InputDecoration(labelText: 'Descrição (Ex: Almoço)'),
              ),
              TextField(
                controller: _valorController,
                decoration: const InputDecoration(labelText: 'Valor (R\$)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),

              // Dropdown para o Motivo
              DropdownButton<Motivo>(
                value: _motivoSelecionado,
                isExpanded: true,
                items: Motivo.values.map((Motivo m) {
                  return DropdownMenuItem(value: m, child: Text(m.name.toUpperCase()));
                }).toList(),
                onChanged: (val) => setState(() => _motivoSelecionado = val!),
              ),

              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _salvarTransacao,
                child: const Text('Salvar Registro'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Meu Controle Financeiro'), centerTitle: true),
      body: _transacoes.isEmpty
          ? const Center(child: Text('Nenhum registro ainda.'))
          : ListView.builder(
              itemCount: _transacoes.length,
              itemBuilder: (ctx, index) {
                final tr = _transacoes[index];
                return ListTile(
                  leading: Icon(
                    tr.tipo == TipoTransacao.entrada ? Icons.add_circle : Icons.remove_circle,
                    color: tr.tipo == TipoTransacao.entrada ? Colors.green : Colors.red,
                  ),
                  title: Text(tr.descricao),
                  subtitle: Text('${tr.motivo.name} - ${tr.data.day}/${tr.data.month}'),
                  trailing: Text(
                    'R\$ ${tr.valor.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormulario(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}