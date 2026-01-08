import 'package:flutter/material.dart';
import '../app_localizations.dart';
import '../screens/settings_screen.dart';

class DrawerWidget extends StatelessWidget{
  final  AppLocalizations  localizations;
  const DrawerWidget({required this.localizations});
  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Drawer(
      child: ListView(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.blue, Colors.purple])),
            child: Text('Weather Pro', style: TextStyle(color: Colors.white, fontSize: 24)),
          ),
          ListTile(title: Text(localizations.translate('myLocations')), onTap: () {}),
          ListTile(title: Text(localizations.translate('favorites')), onTap: () {}),
          // ListTile(title: Text(localizations.translate('history')), onTap: () {}),
          ListTile(
            leading: Icon(Icons.settings),
            title: Text(localizations.translate('settings')),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsScreen())),
          ),
        ],
      ),
    );
  }

  }


