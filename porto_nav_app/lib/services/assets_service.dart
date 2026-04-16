import '../models/asset_location.dart';

class AssetsService {
  final List<Map<String, dynamic>> _rawAssetsData = [
    {
      "nome": "Complexo Carajás (Serra Norte)",
      "categoria": "Mineração",
      "mineral": "Ferro",
      "latitude": -6.0645,
      "longitude": -50.1822,
      "cidade": "Parauapebas",
      "estado": "PA",
      "sistema": "Norte"
    },
    {
      "nome": "Complexo S11D Eliezer Batista",
      "categoria": "Mineração",
      "mineral": "Ferro",
      "latitude": -6.3888,
      "longitude": -50.1555,
      "cidade": "Canaã dos Carajás",
      "estado": "PA",
      "sistema": "Norte"
    },
    {
      "nome": "Terminal Marítimo de Ponta da Madeira",
      "categoria": "Terminal Portuário",
      "latitude": -2.5651,
      "longitude": -44.3686,
      "cidade": "São Luís",
      "estado": "MA",
      "sistema": "Norte"
    },
    {
      "nome": "Porto de Tubarão",
      "categoria": "Terminal Portuário",
      "latitude": -20.2882,
      "longitude": -40.2444,
      "cidade": "Vitória",
      "estado": "ES",
      "sistema": "Sudeste"
    },
    {
      "nome": "Complexo de Itabira",
      "categoria": "Mineração",
      "mineral": "Ferro",
      "latitude": -19.6465,
      "longitude": -43.2185,
      "cidade": "Itabira",
      "estado": "MG",
      "sistema": "Sudeste"
    },
    {
      "nome": "Complexo de Mariana",
      "categoria": "Mineração",
      "mineral": "Ferro",
      "latitude": -20.1417,
      "longitude": -43.4986,
      "cidade": "Mariana",
      "estado": "MG",
      "sistema": "Sudeste"
    },
    {
      "nome": "Terminal da Ilha Guaíba (TIG)",
      "categoria": "Terminal Portuário",
      "latitude": -23.0141,
      "longitude": -44.0267,
      "cidade": "Mangaratiba",
      "estado": "RJ",
      "sistema": "Sul"
    },
    {
      "nome": "Porto de Itaguaí (CPBS)",
      "categoria": "Terminal Portuário",
      "latitude": -22.9238,
      "longitude": -43.8341,
      "cidade": "Itaguaí",
      "estado": "RJ",
      "sistema": "Sul"
    },
    {
      "nome": "Mina de Salobo",
      "categoria": "Mineração",
      "mineral": "Cobre",
      "latitude": -5.7922,
      "longitude": -50.5367,
      "cidade": "Marabá",
      "estado": "PA",
      "sistema": "Norte"
    },
    {
      "nome": "Mina Onça Puma",
      "categoria": "Mineração",
      "mineral": "Níquel",
      "latitude": -6.5055,
      "longitude": -51.0558,
      "cidade": "Ourilândia do Norte",
      "estado": "PA",
      "sistema": "Norte"
    },
    {
      "nome": "Porto de Vila do Conde",
      "categoria": "Terminal Portuário (Níquel)",
      "latitude": -1.5358,
      "longitude": -48.7461,
      "cidade": "Barcarena",
      "estado": "PA",
      "sistema": "Norte"
    },
    {
      "nome": "Complexo Vargem Grande",
      "categoria": "Mineração",
      "mineral": "Ferro",
      "latitude": -20.1420,
      "longitude": -43.9150,
      "cidade": "Nova Lima",
      "estado": "MG",
      "sistema": "Sul"
    }
  ];

  /// Obtem todos os ativos da base
  List<AssetLocation> getAssets() {
    return _rawAssetsData.map((json) => AssetLocation.fromJson(json)).toList();
  }

  /// Adiciona um novo ativo localmente (Simulação de POST para API)
  void addAsset(AssetLocation asset) {
    _rawAssetsData.add({
      "nome": asset.nome,
      "categoria": asset.categoria,
      "mineral": asset.mineral,
      "latitude": asset.latitude,
      "longitude": asset.longitude,
      "cidade": asset.cidade,
      "estado": asset.estado,
      "sistema": asset.sistema
    });
  }
}
