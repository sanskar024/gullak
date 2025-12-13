import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:cluckandegg/models/address_model.dart';
import 'package:cluckandegg/utils/snackbar.dart';

import '../../controllers/address_controller.dart';

class AddAdressScreen extends StatefulWidget {
  final AddressModel? addressModel;
  final int? index; // Add index here

  const AddAdressScreen({Key? key, this.addressModel, this.index})
      : super(key: key);

  @override
  State<AddAdressScreen> createState() => _AddAdressScreenState();
}

class _AddAdressScreenState extends State<AddAdressScreen> {
  final addressController = Get.put<AddressController>(AddressController());
  List<Map<String, dynamic>> allAddresses = [];
  Map<String, dynamic>? selectedAddress;
  List<Map<String, dynamic>> filteredAddresses = [];

  @override
  void initState() {
    super.initState();

    if (widget.addressModel != null) {
      addressController.nameController.text = widget.addressModel!.name;
      addressController.phoneController.text = widget.addressModel!.phone;
      addressController.houseController.text = widget.addressModel!.houseNo;
      addressController.streetController.text = widget.addressModel!.street;
      addressController.cityController.text = widget.addressModel!.city;
      addressController.pincodeController.text = widget.addressModel!.pincode;
      addressController.stateController.text = widget.addressModel!.state;
      addressController.landmarkController.text = widget.addressModel!.landmark;
      addressController.isChecked = widget.addressModel!.defaultaddress;
      addressController.selectedAddressType = widget.addressModel!.addresstype;
    }
    // Fetch all addresses from Firestore
    fetchAllAddresses();

    // Listen for typing in building/area field
    addressController.streetController.addListener(() {
      filterAddresses(addressController.streetController.text.trim());
    });
  }

  Future<void> fetchAllAddresses() async {
    final snapshot =
        await FirebaseFirestore.instance.collection("delivery-addresses").get();

    setState(() {
      allAddresses = snapshot.docs.map((doc) => doc.data()).toList();
    });
  }

  void filterAddresses(String query) {
    if (query.isEmpty) {
      setState(() {
        filteredAddresses = [];
      });
      return;
    }

    setState(() {
      filteredAddresses = allAddresses
          .where((addr) => addr["deliveryLocation"]
              .toString()
              .toLowerCase()
              .startsWith(query.toLowerCase()))
          .toList();
    });
  }

  void fillAddressFields(Map<String, dynamic> selectedAddress) {
    addressController.cityController.text = selectedAddress["city"];
    addressController.pincodeController.text = selectedAddress["pincode"];
    addressController.stateController.text = selectedAddress["state"];
    addressController.streetController.text =
        selectedAddress["deliveryLocation"];

    setState(() {
      filteredAddresses = []; // hide dropdown
    });
  }

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(context);
            }),
        title: Text(
          (widget.addressModel == null) ? 'Add  Address' : 'Save Address',
          textAlign: TextAlign.left,
          style: TextStyle(
              color: Color.fromRGBO(25, 25, 25, 1),
              fontFamily: 'semibold',
              fontSize: height * 0.022,
              letterSpacing: 0,
              fontWeight: FontWeight.normal,
              height: 1),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(15, 0, 10, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: height * 0.01,
              ),
              _buildHeadings(
                  height, width, context, "Full Name ( first and last name)*"),
              SizedBox(
                height: height * 0.01,
              ),
              Container(
                height: height * 0.08,
                width: width * 0.9,
                child: TextField(
                  style: TextStyle(
                    fontSize: height * 0.02,
                  ),
                  controller: addressController.nameController,
                  decoration: InputDecoration(
                    hintText: 'Enter name',
                    hintStyle: TextStyle(color: Colors.grey),

                    isDense: true, // Makes it more compact
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 10),

                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey, width: 0.8),
                      borderRadius: BorderRadius.circular(3),
                    ),

                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey, width: 1.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              _buildHeadings(height, width, context, "Mobile Number*"),
              SizedBox(
                height: height * 0.01,
              ),
              Container(
                height: height * 0.08,
                width: width * 0.9,
                child: TextField(
                  style: TextStyle(
                    fontSize: height * 0.02,
                  ),
                  controller: addressController.phoneController,
                  decoration: InputDecoration(
                    hintText: 'Enter',
                    hintStyle: TextStyle(color: Colors.grey),
                    labelStyle: TextStyle(
                      color: Colors.grey,
                    ),
                    floatingLabelStyle: TextStyle(
                      color: Colors.grey,
                    ),
                    isDense: true, // Makes it more compact
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 10),

                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey, width: 0.8),
                      borderRadius: BorderRadius.circular(3),
                    ),

                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey, width: 1.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),

              _buildHeadings(
                  height, width, context, "Building name, Area, colony *"),
              SizedBox(
                height: height * 0.01,
              ),
              Container(
                height: height * 0.08,
                width: width * 0.9,
                child: TextField(
                  style: TextStyle(
                    fontSize: height * 0.02,
                  ),
                  controller: addressController.streetController,
                  decoration: InputDecoration(
                    hintText: 'Enter',
                    hintStyle: TextStyle(color: Colors.grey),
                    labelStyle: TextStyle(
                      color: Colors.grey,
                    ),
                    floatingLabelStyle: TextStyle(
                      color: Colors.grey,
                    ),
                    isDense: true, // Makes it more compact
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 10),

                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey, width: 0.8),
                      borderRadius: BorderRadius.circular(3),
                    ),

                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey, width: 1.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              // Building Name Input + Suggestions
              // DropdownButtonFormField<Map<String, dynamic>>(
              //   initialValue: selectedAddress,
              //   isExpanded: false,
              //   hint: const Text(
              //     "Select address",
              //     style: TextStyle(color: Colors.grey),
              //   ),
              //   items: allAddresses.map((addr) {
              //     return DropdownMenuItem<Map<String, dynamic>>(
              //       value: addr,
              //       child: Text(
              //         // 👈 only apartment name shown
              //         addr["deliveryLocation"],
              //         style: const TextStyle(fontSize: 14),
              //       ),
              //     );
              //   }).toList(),
              //   onChanged: (addr) {
              //     if (addr != null) {
              //       // Print the full selected object
              //       print("Selected Address: $addr");
              //       print(
              //           "City: ${addr["city"]}, State: ${addr["state"]}, Pincode: ${addr["pincode"]}");

              //       fillAddressFields(addr);
              //       setState(() {
              //         selectedAddress = addr;
              //       });
              //     }
              //   },
              //   decoration: InputDecoration(
              //     contentPadding:
              //         const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              //     border: OutlineInputBorder(
              //       borderRadius: BorderRadius.circular(4),
              //       borderSide:
              //           const BorderSide(color: Colors.grey, width: 0.8),
              //     ),
              //   ),
              // ),

              SizedBox(
                height: height * 0.01,
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeadings(height, width, context, "House no "),
                      SizedBox(
                        height: height * 0.01,
                      ),
                      Container(
                        height: height * 0.07,
                        width: width * 0.44,
                        child: TextField(
                          style: TextStyle(
                            fontSize: height * 0.02,
                          ),
                          controller: addressController.houseController,
                          decoration: InputDecoration(
                            hintText: 'Enter',
                            hintStyle: TextStyle(color: Colors.grey),
                            labelStyle: TextStyle(
                              color: Colors.grey,
                            ),
                            floatingLabelStyle: TextStyle(
                              color: Colors.grey,
                            ),
                            isDense: true, // Makes it more compact
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),

                            enabledBorder: OutlineInputBorder(
                              borderSide:
                                  BorderSide(color: Colors.grey, width: 0.8),
                              borderRadius: BorderRadius.circular(3),
                            ),

                            focusedBorder: OutlineInputBorder(
                              borderSide:
                                  BorderSide(color: Colors.grey, width: 1.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    width: width * 0.02,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeadings(height, width, context, "Pincode *"),
                      SizedBox(
                        height: height * 0.01,
                      ),
                      Container(
                        height: height * 0.07,
                        width: width * 0.44,
                        child: TextField(
                          style: TextStyle(
                            fontSize: height * 0.02,
                          ),
                          controller: addressController.pincodeController,
                          decoration: InputDecoration(
                            hintText: 'Enter',
                            hintStyle: TextStyle(color: Colors.grey),
                            labelStyle: TextStyle(
                              color: Colors.grey,
                            ),
                            floatingLabelStyle: TextStyle(
                              color: Colors.grey,
                            ),
                            isDense: true, // Makes it more compact
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),

                            enabledBorder: OutlineInputBorder(
                              borderSide:
                                  BorderSide(color: Colors.grey, width: 0.8),
                              borderRadius: BorderRadius.circular(3),
                            ),

                            focusedBorder: OutlineInputBorder(
                              borderSide:
                                  BorderSide(color: Colors.grey, width: 1.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  /*SizedBox(width: width*0.02,),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: height*0.03,),
                      InkWell(
                        onTap: ()
                        {

                          addressController.fillTextswithLoction();
                        },
                        child: Container(

                          height: height*0.053,
                          width: width*0.44,
                          decoration: BoxDecoration(
                            borderRadius : BorderRadius.only(
                              topLeft: Radius.circular(4),
                              topRight: Radius.circular(4),
                              bottomLeft: Radius.circular(4),
                              bottomRight: Radius.circular(4),
                            ),
                            color : Color.fromRGBO(13, 118, 0, 1),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                               SvgPicture.asset("assets/images/location.svg"),
                              SizedBox(width: width*0.03,),
                              Text('Current Location', textAlign: TextAlign.left, style: TextStyle(
                                  color: Color.fromRGBO(239, 239, 239, 1),
                                  fontFamily: 'Inter',
                                  fontSize: height*0.016,
                                  letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                                  fontWeight: FontWeight.normal,
                                  height: 1
                              ),)
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),*/
                ],
              ),
              //   SizedBox(height: height*0.01,),

              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeadings(height, width, context, "State *"),
                      SizedBox(
                        height: height * 0.01,
                      ),
                      Container(
                        height: height * 0.07,
                        width: width * 0.44,
                        child: TextField(
                          style: TextStyle(
                            fontSize: height * 0.02,
                          ),
                          controller: addressController.stateController,
                          decoration: InputDecoration(
                            hintText: 'Enter',
                            hintStyle: TextStyle(color: Colors.grey),
                            labelStyle: TextStyle(
                              color: Colors.grey,
                            ),
                            floatingLabelStyle: TextStyle(
                              color: Colors.grey,
                            ),
                            isDense: true, // Makes it more compact
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),

                            enabledBorder: OutlineInputBorder(
                              borderSide:
                                  BorderSide(color: Colors.grey, width: 0.8),
                              borderRadius: BorderRadius.circular(3),
                            ),

                            focusedBorder: OutlineInputBorder(
                              borderSide:
                                  BorderSide(color: Colors.grey, width: 1.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    width: width * 0.02,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeadings(height, width, context, "City *"),
                      SizedBox(
                        height: height * 0.01,
                      ),
                      Container(
                        height: height * 0.07,
                        width: width * 0.44,
                        child: TextField(
                          style: TextStyle(
                            fontSize: height * 0.02,
                          ),
                          controller: addressController.cityController,
                          decoration: InputDecoration(
                            hintText: 'Enter',
                            hintStyle: TextStyle(color: Colors.grey),
                            labelStyle: TextStyle(
                              color: Colors.grey,
                            ),
                            floatingLabelStyle: TextStyle(
                              color: Colors.grey,
                            ),
                            isDense: true, // Makes it more compact
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),

                            enabledBorder: OutlineInputBorder(
                              borderSide:
                                  BorderSide(color: Colors.grey, width: 0.8),
                              borderRadius: BorderRadius.circular(3),
                            ),

                            focusedBorder: OutlineInputBorder(
                              borderSide:
                                  BorderSide(color: Colors.grey, width: 1.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(
                height: height * 0.01,
              ),

              /* _buildHeadings(height,width,context,"Flat or House no"),
              SizedBox(height: height*0.01,),
              Container(
                height: height*0.08,
                width: width*0.9,
                child: TextField(
                  style: TextStyle(
                    fontSize: height*0.02,

                  ),
                  controller: addressController.houseController,
                  decoration: InputDecoration(

                    hintText: 'Enter',
                    hintStyle: TextStyle(
                        color: Colors.grey
                    ),
                    labelStyle: TextStyle(
                      color: Colors.grey,
                    ),
                    floatingLabelStyle: TextStyle(
                      color: Colors.grey,

                    ),
                    isDense: true, // Makes it more compact
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),


                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey, width: 0.8),
                      borderRadius: BorderRadius.circular(3),

                    ),


                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey, width: 1.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),



              _buildHeadings(height,width,context,"Landmark "),
              SizedBox(height: height*0.01,),
              Container(
                height: height*0.08,
                width: width*0.9,
                child: TextField(
                  style: TextStyle(
                    fontSize: height*0.02,

                  ),
                  controller: addressController.landmarkController,
                  decoration: InputDecoration(

                    hintText: 'E.g. near apollo hospital',
                    hintStyle: TextStyle(
                      color: Colors.grey
                    ),
                    labelStyle: TextStyle(
                      color: Colors.grey,
                    ),
                    floatingLabelStyle: TextStyle(
                      color: Colors.grey,

                    ),
                    isDense: true, // Makes it more compact
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),


                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey, width: 0.8),
                      borderRadius: BorderRadius.circular(3),

                    ),


                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey, width: 1.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),*/

              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () {
                      print("Tapped");
                      setState(() {
                        addressController.isChecked =
                            !addressController.isChecked;
                      });
                    },
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: (addressController.isChecked)
                            ? Color(0XFF2E7D32)
                            : Colors.grey.withOpacity(0.3),
                        border: Border.all(color: Color(0XFF2E7D32), width: 2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: (addressController.isChecked)
                          ? Icon(Icons.check, size: 16, color: Colors.white)
                          : null,
                    ),
                  ),
                  SizedBox(width: width * 0.04),
                  Text(
                    'Make as my default address',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      color: Color.fromRGBO(25, 25, 25, 1),
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                      height: 1,
                    ),
                  )
                ],
              ),

              /*  SizedBox(height: height*0.025,),
              Text('Address type', textAlign: TextAlign.left, style: TextStyle(
                  color: Color.fromRGBO(25, 25, 25, 1),
                  fontFamily: 'Inter',
                  fontSize: height*0.019,
                  letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                  fontWeight: FontWeight.normal,
                  height: 1
              ),),
              SizedBox(height: height*0.015,),
              Row(
                children: [
                  _buildAddressTypeCard(
                    height,
                    width,
                    context,
                    "House",
                    "address_home.svg",
                    addressController.selectedAddressType,
                        () {
                      setState(() {
                       addressController.selectedAddressType = "House";
                      });
                    },
                  ),
                  SizedBox(width: width * 0.05),
                  _buildAddressTypeCard(
                    height,
                    width,
                    context,
                    "Business",
                    "address_business.svg",
                    addressController.selectedAddressType,
                        () {
                      setState(() {
                        addressController.selectedAddressType = "Business";
                      });
                    },
                  ),
                ],
              ),*/

              SizedBox(
                height: height * 0.025,
              ),
              InkWell(
                onTap: () {
                  String? validationResult = validateInputs();
                  if (validationResult == null) {
                    // All inputs valid
                    print("Proceed to save the address");
                    if (widget.addressModel == null) {
                      addressController.addAddressToFirestore(context);
                      Get.back();
                    } else {
                      addressController
                          .updateAddressAtIndex(widget.index ?? -1);
                      Get.back();
                    }
                  } else {
                    snackBarMsg("${validationResult}");
                  }
                },
                child: Container(
                  width: width * 0.9,
                  height: height * 0.07,
                  decoration: BoxDecoration(
                      color: Color(0XFF2E7D32),
                      borderRadius: BorderRadius.circular(10)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        (widget.addressModel == null)
                            ? 'Add  Address'
                            : 'Save Address',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                            color: Color.fromRGBO(255, 255, 255, 1),
                            fontFamily: 'semibold',
                            fontSize: height * 0.022,
                            letterSpacing:
                                0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.normal,
                            height: 1),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeadings(height, width, context, string) {
    return Text(
      string,
      textAlign: TextAlign.left,
      style: TextStyle(
          color: Color.fromRGBO(25, 25, 25, 1),
          fontFamily: 'Inter',
          fontSize: height * 0.019,
          letterSpacing:
              0 /*percentages not used in flutter. defaulting to zero*/,
          fontWeight: FontWeight.normal,
          height: 1),
    );
  }

  Widget _buildAddressTypeCard(
      double height,
      double width,
      BuildContext context,
      String hometype,
      String image,
      String selectedType,
      VoidCallback onTap) {
    final isSelected = hometype == selectedType;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color:
              isSelected ? Colors.green.withOpacity(0.2) : Colors.transparent,
          border: Border.all(
            color: isSelected ? Colors.green : Colors.grey,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                hometype,
                style: TextStyle(
                  color: Color.fromRGBO(76, 76, 76, 1),
                  fontFamily: 'Inter',
                  fontSize: height * 0.017,
                  fontWeight: FontWeight.normal,
                ),
              ),
              SizedBox(width: width * 0.02),
              SvgPicture.asset("assets/images/$image")
            ],
          ),
        ),
      ),
    );
  }

  String? validateInputs() {
    if (addressController.nameController.text.trim().length < 4) {
      return "Name must be at least 4 characters long.";
    }

    String phone = addressController.phoneController.text.trim();
    if (phone.length != 10 || !RegExp(r'^\d{10}$').hasMatch(phone)) {
      return "Phone number must be exactly 10 digits.";
    }

    String pincode = addressController.pincodeController.text.trim();
    if (pincode.length != 6 || !RegExp(r'^\d{6}$').hasMatch(pincode)) {
      return "Pincode must be exactly 6 digits.";
    }

    if (addressController.stateController.text.trim().isEmpty) {
      return "State cannot be empty.";
    }

    if (addressController.cityController.text.trim().isEmpty) {
      return "City cannot be empty.";
    }

    if (addressController.streetController.text.trim().isEmpty) {
      return "Area cannot be empty.";
    }

    return null; // All validations passed
  }
}
