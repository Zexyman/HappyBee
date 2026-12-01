import 'package:flutter/material.dart';

import 'brand.dart';
import 'data.dart';

class AvatarBadge extends StatelessWidget {
  const AvatarBadge(this.avatar, {super.key});

  final ChildAvatar avatar;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 25,
      backgroundColor: Colors.white,
      foregroundColor: brandBlue,
      child: switch (avatar) {
        ChildAvatar.bee => const BeeMark(size: 34),
        ChildAvatar.star => const Icon(Icons.star_rounded, size: 30),
        ChildAvatar.flower => const Icon(Icons.local_florist_rounded, size: 29),
      },
    );
  }
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.repository, required this.child});

  final GuardianRepository repository;
  final ChildProfile? child;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.child?.name);
  late int? _age = widget.child?.age;
  late ChildAvatar _avatar = widget.child?.avatar ?? ChildAvatar.bee;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.repository
          .saveChild(
            ChildProfile(
              id: widget.child?.id ?? ChildProfile.primaryId,
              name: _name.text.trim(),
              age: _age!,
              avatar: _avatar,
            ),
          )
          .timeout(const Duration(seconds: 20));
      if (mounted) {
        setState(() => _saving = false);
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = dataError(error);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.child == null ? 'Crear perfil' : 'Editar perfil'),
        ),
        body: SafeArea(
          child: PageBody(
            children: [
              Center(child: AvatarBadge(_avatar)),
              const SizedBox(height: 16),
              const Text('Escribe un alias ficticio para la demostración.'),
              const SizedBox(height: 16),
              Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _name,
                      enabled: !_saving,
                      textCapitalization: TextCapitalization.words,
                      maxLength: 40,
                      decoration: const InputDecoration(
                        labelText: 'Alias infantil',
                      ),
                      validator: (value) => (value?.trim().length ?? 0) < 2
                          ? 'Escribe al menos dos caracteres.'
                          : null,
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<int>(
                      initialValue: _age,
                      decoration: const InputDecoration(labelText: 'Edad'),
                      items: [
                        for (var age = 7; age <= 12; age++)
                          DropdownMenuItem(
                            value: age,
                            child: Text('$age años'),
                          ),
                      ],
                      onChanged: _saving ? null : (value) => _age = value,
                      validator: (value) =>
                          value == null ? 'Selecciona una edad.' : null,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Avatar',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final avatar in ChildAvatar.values)
                          ChoiceChip(
                            label: Text(avatar.label),
                            selected: _avatar == avatar,
                            onSelected: _saving
                                ? null
                                : (_) => setState(() => _avatar = avatar),
                          ),
                      ],
                    ),
                    if (_error != null) ErrorNotice(_error!),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _saving ? null : _save,
                      child: Text(_saving ? 'Guardando…' : 'Guardar perfil'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
