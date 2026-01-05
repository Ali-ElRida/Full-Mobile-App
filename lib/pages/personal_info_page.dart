import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';

class PersonalInfoPage extends StatefulWidget {
  final int userId;

  const PersonalInfoPage({Key? key, required this.userId}) : super(key: key);

  @override
  _PersonalInfoPageState createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
  final ApiService apiService = ApiService();
  final _formKey = GlobalKey<FormState>();

  String? gender;
  double? height;
  double? weight;
  DateTime? birthday;

  bool isLoading = false;
  String message = '';

  @override
  void initState() {
    super.initState();
    _fetchPersonalInfo();
  }

  Future<void> _fetchPersonalInfo() async {
    setState(() {
      isLoading = true;
      message = '';
    });

    try {
      var response = await apiService.getPersonalInfo(widget.userId);

      if (response['success']) {
        var info = response['personal_info'];
        setState(() {
          gender = info['gender'];
          height = info['height'].toDouble();
          weight = info['weight'].toDouble();
          birthday = DateTime.parse(info['birthday']);
          isLoading = false;
        });
      } else {
        setState(() {
          message = response['message'];
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        message = 'Failed to load personal info.';
        isLoading = false;
      });
      print('Error fetching personal info: $e');
    }
  }

  Future<void> _savePersonalInfo() async {
    if (_formKey.currentState!.validate()) {
      if (gender == null || birthday == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select gender and birthday.')),
        );
        return;
      }

      setState(() {
        isLoading = true;
        message = '';
      });

      String birthdayStr = DateFormat('yyyy-MM-dd').format(birthday!);

      try {
        var response = await apiService.savePersonalInfo(
          widget.userId,
          gender!,
          height!,
          weight!,
          birthdayStr,
        );

        if (response['success']) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response['message']),
              backgroundColor: Colors.deepOrange,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response['message']),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save personal info: $e'),
            backgroundColor: Colors.red,
          ),
        );
        print('Error saving personal info: $e');
      } finally {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _selectBirthday() async {
    DateTime initialDate = birthday ?? DateTime(2000, 1, 1);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.deepOrange,
              onPrimary: Colors.white,
              onSurface: Colors.deepOrange,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Colors.deepOrange,
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != birthday) {
      setState(() {
        birthday = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Personal Info',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.deepOrange,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    if (message.isNotEmpty)
                      Text(
                        message,
                        style: const TextStyle(color: Colors.red),
                      ),
                    const SizedBox(height: 10.0),
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          DropdownButtonFormField<String>(
                            decoration: const InputDecoration(
                              labelText: 'Gender',
                              labelStyle: TextStyle(color: Colors.deepOrange),
                              border: OutlineInputBorder(),
                              prefixIcon:
                                  Icon(Icons.person, color: Colors.deepOrange),
                            ),
                            value: gender,
                            items: const [
                              DropdownMenuItem(
                                value: 'Male',
                                child: Text(
                                  'Male',
                                  style: TextStyle(color: Colors.deepOrange),
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'Female',
                                child: Text(
                                  'Female',
                                  style: TextStyle(color: Colors.deepOrange),
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'Other',
                                child: Text(
                                  'Other',
                                  style: TextStyle(color: Colors.deepOrange),
                                ),
                              ),
                            ],
                            onChanged: (val) {
                              setState(() {
                                gender = val;
                              });
                            },
                            validator: (val) {
                              if (val == null || val.isEmpty) {
                                return 'Please select your gender';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20.0),

                          TextFormField(
                            style: TextStyle(color: Colors.deepOrange),
                            initialValue:
                                height != null ? height.toString() : '',
                            decoration: const InputDecoration(
                              labelText: 'Height (cm)',
                              labelStyle: TextStyle(color: Colors.deepOrange),
                              border: OutlineInputBorder(),
                              prefixIcon:
                                  Icon(Icons.height, color: Colors.deepOrange),
                            ),
                            keyboardType:
                                TextInputType.numberWithOptions(decimal: true),
                            onChanged: (val) {
                              height = double.tryParse(val);
                            },
                            validator: (val) {
                              if (val == null || val.isEmpty) {
                                return 'Please enter your height';
                              }
                              double? parsed = double.tryParse(val);
                              if (parsed == null || parsed <= 0) {
                                return 'Enter a valid height';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20.0),

                          TextFormField(
                            style: TextStyle(color: Colors.deepOrange),
                            initialValue:
                                weight != null ? weight.toString() : '',
                            decoration: const InputDecoration(
                              labelText: 'Weight (kg)',
                              labelStyle: TextStyle(color: Colors.deepOrange),
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.monitor_weight,
                                  color: Colors.deepOrange),
                            ),
                            keyboardType:
                                TextInputType.numberWithOptions(decimal: true),
                            onChanged: (val) {
                              weight = double.tryParse(val);
                            },
                            validator: (val) {
                              if (val == null || val.isEmpty) {
                                return 'Please enter your weight';
                              }
                              double? parsed = double.tryParse(val);
                              if (parsed == null || parsed <= 0) {
                                return 'Enter a valid weight';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20.0),

                          // Birthday Picker
                          GestureDetector(
                            onTap: _selectBirthday,
                            child: AbsorbPointer(
                              child: TextFormField(
                                decoration: const InputDecoration(
                                  labelText: 'Birthday',
                                  labelStyle:
                                      TextStyle(color: Colors.deepOrange),
                                  border: OutlineInputBorder(),
                                  suffixIcon: Icon(Icons.calendar_today,
                                      color: Colors.deepOrange),
                                  prefixIcon: Icon(Icons.cake,
                                      color: Colors.deepOrange),
                                ),
                                controller: TextEditingController(
                                  text: birthday != null
                                      ? DateFormat(
                                          'yyyy-MM-dd',
                                        ).format(birthday!)
                                      : '',
                                ),
                                validator: (val) {
                                  if (val == null || val.isEmpty) {
                                    return 'Please select your birthday';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 30.0),

                          // Save Button
                          ElevatedButton(
                            onPressed: isLoading ? null : _savePersonalInfo,
                            child: isLoading
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    'Save',
                                    style: TextStyle(color: Colors.white),
                                  ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepOrange,
                              minimumSize: const Size.fromHeight(50),
                            ),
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
