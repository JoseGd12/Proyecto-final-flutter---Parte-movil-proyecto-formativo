import 'cliente.dart';
import 'barbero.dart';

class Venta {
  final int? id;
  final String numero;
  final String? fechaRegistro;
  final int clienteId;
  final int barberoId;
  final String metodoPago;
  final double subtotal;
  final double porcentajeDescuento;
  final double total;
  final bool? estado;
  final Cliente? cliente;
  final Barbero? barbero;
  final List<DetalleVenta>? detalles;

  Venta({
    this.id,
    required this.numero,
    this.fechaRegistro,
    required this.clienteId,
    required this.barberoId,
    required this.metodoPago,
    required this.subtotal,
    required this.porcentajeDescuento,
    required this.total,
    this.estado,
    this.cliente,
    this.barbero,
    this.detalles,
  });

  factory Venta.fromJson(Map<String, dynamic> json) {
    return Venta(
      id: json['id'] ?? json['ID'],
      numero: json['numero'] ?? json['Numero'] ?? '',
      fechaRegistro: json['fechaRegistro'] ?? json['FechaRegistro'],
      clienteId: json['clienteId'] ?? json['ClienteID'] ?? 0,
      barberoId: json['barberoId'] ?? json['BarberoID'] ?? 0,
      metodoPago: json['metodoPago'] ?? json['MetodoPago'] ?? '',
      subtotal: (json['subtotal'] ?? json['Subtotal'] ?? 0).toDouble(),
      porcentajeDescuento: (json['porcentajeDescuento'] ?? json['PorcentajeDescuento'] ?? 0).toDouble(),
      total: (json['total'] ?? json['Total'] ?? 0).toDouble(),
      estado: json['estado'] ?? json['Estado'],
      cliente: json['cliente'] != null ? Cliente.fromJson(json['cliente']) : null,
      barbero: json['barbero'] != null ? Barbero.fromJson(json['barbero']) : null,
      detalles: json['detalles'] != null 
          ? (json['detalles'] as List).map((d) => DetalleVenta.fromJson(d)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'numero': numero,
      'fechaRegistro': fechaRegistro,
      'clienteId': clienteId,
      'barberoId': barberoId,
      'metodoPago': metodoPago,
      'subtotal': subtotal,
      'porcentajeDescuento': porcentajeDescuento,
      'total': total,
      'estado': estado,
      if (detalles != null) 'detalles': detalles!.map((d) => d.toJson()).toList(),
    };
  }
}

class DetalleVenta {
  final int? id;
  final int ventaId;
  final int? productoId;
  final int? servicioId;
  final int? paqueteId;
  final int cantidad;
  final double precioUnitario;
  final double? subTotal;

  DetalleVenta({
    this.id,
    required this.ventaId,
    this.productoId,
    this.servicioId,
    this.paqueteId,
    required this.cantidad,
    required this.precioUnitario,
    this.subTotal,
  });

  factory DetalleVenta.fromJson(Map<String, dynamic> json) {
    return DetalleVenta(
      id: json['id'] ?? json['ID'],
      ventaId: json['ventaId'] ?? json['VentaID'] ?? 0,
      productoId: json['productoId'] ?? json['ProductoID'],
      servicioId: json['servicioId'] ?? json['ServicioID'],
      paqueteId: json['paqueteId'] ?? json['PaqueteID'],
      cantidad: json['cantidad'] ?? json['Cantidad'] ?? 0,
      precioUnitario: (json['precioUnitario'] ?? json['PrecioUnitario'] ?? 0).toDouble(),
      subTotal: json['subTotal'] != null ? (json['subTotal'] ?? json['SubTotal']).toDouble() : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ventaId': ventaId,
      'productoId': productoId,
      'servicioId': servicioId,
      'paqueteId': paqueteId,
      'cantidad': cantidad,
      'precioUnitario': precioUnitario,
      'subTotal': subTotal,
    };
  }
}

