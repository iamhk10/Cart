import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/address.dart';
import '../providers/address_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import 'feedback.dart';

/// Opens the add/edit address form. Saving also selects the address.
Future<void> openAddressForm(BuildContext context, {Address? initial}) {
  return Navigator.push(
    context,
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (BuildContext _) => AddressFormScreen(initial: initial),
    ),
  );
}

class AddressFormScreen extends StatefulWidget {
  const AddressFormScreen({super.key, this.initial});

  final Address? initial;

  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends State<AddressFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name =
      TextEditingController(text: widget.initial?.name);
  late final TextEditingController _phone =
      TextEditingController(text: widget.initial?.phone);
  late final TextEditingController _street =
      TextEditingController(text: widget.initial?.street);
  late final TextEditingController _city =
      TextEditingController(text: widget.initial?.city);
  late final TextEditingController _state =
      TextEditingController(text: widget.initial?.state);
  late final TextEditingController _pincode =
      TextEditingController(text: widget.initial?.pincode);
  late String _tag = widget.initial?.tag ?? Address.tags.first;

  @override
  void dispose() {
    for (final TextEditingController c in <TextEditingController>[
      _name,
      _phone,
      _street,
      _city,
      _state,
      _pincode,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      showSnack(context, 'Please fix the highlighted fields');
      return;
    }
    final AddressProvider addresses = context.read<AddressProvider>();
    final String pincode = _pincode.text.trim();
    addresses.save(Address(
      id: widget.initial?.id ?? addresses.newId(),
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      street: _street.text.trim(),
      city: _city.text.trim(),
      state: _state.text.trim(),
      pincode: pincode,
      tag: _tag,
    ));
    context.read<UserProvider>().setPincode(pincode);
    showSnack(context, 'Address saved');
    Navigator.pop(context);
  }

  Widget _field(
    String key,
    String label,
    TextEditingController controller,
    String? Function(String?) validator, {
    TextInputType? keyboard,
    List<TextInputFormatter>? formatters,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: TextFormField(
        key: Key(key),
        controller: controller,
        validator: validator,
        keyboardType: keyboard,
        inputFormatters: formatters,
        textInputAction: TextInputAction.next,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initial == null ? 'Add address' : 'Edit address'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          // A Column keeps every field built, so all of them are validated.
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _field('address-name', 'Full name', _name, Validators.name),
                _field(
                  'address-phone',
                  '10-digit mobile number',
                  _phone,
                  Validators.phone,
                  keyboard: TextInputType.phone,
                  formatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                ),
                _field(
                  'address-street',
                  'House no., street, area',
                  _street,
                  (String? v) => Validators.required(v, 'Street / house'),
                ),
                _field(
                  'address-city',
                  'City',
                  _city,
                  (String? v) => Validators.required(v, 'City'),
                ),
                _field(
                  'address-state',
                  'State',
                  _state,
                  (String? v) => Validators.required(v, 'State'),
                ),
                _field(
                  'address-pincode',
                  '6-digit pincode',
                  _pincode,
                  Validators.pincode,
                  keyboard: TextInputType.number,
                  formatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                ),
                const Text('Save as'),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: <Widget>[
                    for (final String tag in Address.tags)
                      ChoiceChip(
                        label: Text(tag),
                        selected: _tag == tag,
                        onSelected: (bool _) => setState(() => _tag = tag),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                FilledButton(
                  onPressed: _save,
                  child: const Text('Save address'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
