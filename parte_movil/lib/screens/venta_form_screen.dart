import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/venta.dart';
import '../models/cliente.dart';
import '../models/barbero.dart';
import '../models/producto.dart';
import '../models/servicio.dart';
import '../models/paquete.dart';
import '../services/venta_service.dart';
import '../services/auxiliar_service.dart';

class VentaFormScreen extends StatefulWidget {
  final Venta? venta;

  const VentaFormScreen({super.key, this.venta});

  @override
  State<VentaFormScreen> createState() => _VentaFormScreenState();
}

class _VentaFormScreenState extends State<VentaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final VentaService _ventaService = VentaService();
  final AuxiliarService _auxiliarService = AuxiliarService();

  List<Cliente> _clientes = [];
  List<Barbero> _barberos = [];
  List<Producto> _productos = [];
  List<Servicio> _servicios = [];
  List<Paquete> _paquetes = [];

  Cliente? _clienteSeleccionado;
  Barbero? _barberoSeleccionado;
  String _metodoPago = 'Efectivo';
  double _porcentajeDescuento = 0.0;

  List<DetalleVentaItem> _detalles = [];
  bool _isLoading = false;
  bool _isLoadingData = true;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
    if (widget.venta != null) {
      _clienteSeleccionado = widget.venta!.cliente;
      _barberoSeleccionado = widget.venta!.barbero;
      _metodoPago = widget.venta!.metodoPago;
      _porcentajeDescuento = widget.venta!.porcentajeDescuento;
      if (widget.venta!.detalles != null) {
        _detalles = widget.venta!.detalles!.map((d) {
          return DetalleVentaItem(
            productoId: d.productoId,
            servicioId: d.servicioId,
            paqueteId: d.paqueteId,
            cantidad: d.cantidad,
            precioUnitario: d.precioUnitario,
          );
        }).toList();
      }
    }
  }

  Future<void> _cargarDatos() async {
    try {
      final clientes = await _auxiliarService.obtenerClientes();
      final barberos = await _auxiliarService.obtenerBarberos();
      final productos = await _auxiliarService.obtenerProductos();
      final servicios = await _auxiliarService.obtenerServicios();
      final paquetes = await _auxiliarService.obtenerPaquetes();

      setState(() {
        _clientes = clientes;
        _barberos = barberos;
        _productos = productos;
        _servicios = servicios;
        _paquetes = paquetes;
        _isLoadingData = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingData = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar datos: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  double get _subtotal {
    return _detalles.fold(0.0, (sum, item) => sum + (item.precioUnitario * item.cantidad));
  }

  double get _descuento {
    return _subtotal * (_porcentajeDescuento / 100);
  }

  double get _total {
    return _subtotal - _descuento;
  }

  void _agregarDetalle() {
    setState(() {
      _detalles.add(DetalleVentaItem(
        productoId: null,
        servicioId: null,
        paqueteId: null,
        cantidad: 1,
        precioUnitario: 0.0,
      ));
    });
  }

  void _eliminarDetalle(int index) {
    setState(() {
      _detalles.removeAt(index);
    });
  }

  Future<void> _guardarVenta() async {
    if (_formKey.currentState!.validate()) {
      if (_clienteSeleccionado == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Por favor seleccione un cliente'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      if (_barberoSeleccionado == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Por favor seleccione un barbero'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      if (_detalles.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Por favor agregue al menos un detalle'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      setState(() {
        _isLoading = true;
      });

      try {
        final numero = widget.venta?.numero ?? 
            'VTA-${DateFormat('yyyyMMddHHmmss').format(DateTime.now())}';

        // Convertir detalles a DetalleVenta
        final detallesVenta = _detalles.map((d) {
          return DetalleVenta(
            ventaId: widget.venta?.id ?? 0,
            productoId: d.productoId,
            servicioId: d.servicioId,
            paqueteId: d.paqueteId,
            cantidad: d.cantidad,
            precioUnitario: d.precioUnitario,
            subTotal: d.precioUnitario * d.cantidad,
          );
        }).toList();

        final venta = Venta(
          id: widget.venta?.id,
          numero: numero,
          clienteId: _clienteSeleccionado!.id!,
          barberoId: _barberoSeleccionado!.id!,
          metodoPago: _metodoPago,
          subtotal: _subtotal,
          porcentajeDescuento: _porcentajeDescuento,
          total: _total,
          detalles: detallesVenta,
        );

        if (widget.venta == null) {
          await _ventaService.crearVenta(venta);
        } else {
          await _ventaService.actualizarVenta(venta);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(widget.venta == null 
                  ? 'Venta creada exitosamente' 
                  : 'Venta actualizada exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al guardar venta: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.venta == null ? 'Nueva Venta' : 'Editar Venta'),
        backgroundColor: Colors.brown.shade800,
        foregroundColor: Colors.white,
      ),
      body: _isLoadingData
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Cliente
                    DropdownButtonFormField<Cliente>(
                      initialValue: _clienteSeleccionado,
                      decoration: const InputDecoration(
                        labelText: 'Cliente *',
                        border: OutlineInputBorder(),
                      ),
                      items: _clientes.map((cliente) {
                        return DropdownMenuItem(
                          value: cliente,
                          child: Text(cliente.nombreCompleto),
                        );
                      }).toList(),
                      onChanged: (cliente) {
                        setState(() {
                          _clienteSeleccionado = cliente;
                        });
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Seleccione un cliente';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    // Barbero
                    DropdownButtonFormField<Barbero>(
                      initialValue: _barberoSeleccionado,
                      decoration: const InputDecoration(
                        labelText: 'Barbero *',
                        border: OutlineInputBorder(),
                      ),
                      items: _barberos.map((barbero) {
                        return DropdownMenuItem(
                          value: barbero,
                          child: Text(barbero.nombreCompleto),
                        );
                      }).toList(),
                      onChanged: (barbero) {
                        setState(() {
                          _barberoSeleccionado = barbero;
                        });
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Seleccione un barbero';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    // Método de Pago
                    DropdownButtonFormField<String>(
                      initialValue: _metodoPago,
                      decoration: const InputDecoration(
                        labelText: 'Método de Pago *',
                        border: OutlineInputBorder(),
                      ),
                      items: ['Efectivo', 'Tarjeta', 'Transferencia'].map((metodo) {
                        return DropdownMenuItem(
                          value: metodo,
                          child: Text(metodo),
                        );
                      }).toList(),
                      onChanged: (metodo) {
                        setState(() {
                          _metodoPago = metodo!;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    // Porcentaje de Descuento
                    TextFormField(
                      initialValue: _porcentajeDescuento.toString(),
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Porcentaje de Descuento (%)',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _porcentajeDescuento = double.tryParse(value) ?? 0.0;
                        });
                      },
                    ),
                    const SizedBox(height: 24),
                    // Detalles
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Detalles de Venta',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: _agregarDetalle,
                          color: Colors.brown.shade800,
                        ),
                      ],
                    ),
                    ..._detalles.asMap().entries.map((entry) {
                      final index = entry.key;
                      final detalle = entry.value;
                      return _buildDetalleItem(index, detalle);
                    }),
                    const SizedBox(height: 24),
                    // Resumen
                    Card(
                      color: Colors.brown.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Subtotal:'),
                                Text('\$${_subtotal.toStringAsFixed(2)}'),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Descuento (${_porcentajeDescuento.toStringAsFixed(2)}%):'),
                                Text('-\$${_descuento.toStringAsFixed(2)}'),
                              ],
                            ),
                            const Divider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total:',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '\$${_total.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.brown,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Botón Guardar
                    ElevatedButton(
                      onPressed: _isLoading ? null : _guardarVenta,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.brown.shade800,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'Guardar Venta',
                              style: TextStyle(fontSize: 16),
                            ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildDetalleItem(int index, DetalleVentaItem detalle) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int?>(
                    initialValue: detalle.productoId ?? detalle.servicioId ?? detalle.paqueteId,
                    decoration: const InputDecoration(
                      labelText: 'Producto/Servicio/Paquete',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: [
                      ..._productos.map((p) => DropdownMenuItem(
                            value: p.id,
                            child: Text('Producto: ${p.nombre}'),
                          )),
                      ..._servicios.map((s) => DropdownMenuItem(
                            value: s.id,
                            child: Text('Servicio: ${s.nombre}'),
                          )),
                      ..._paquetes.map((paq) => DropdownMenuItem(
                            value: paq.id,
                            child: Text('Paquete: ${paq.nombre}'),
                          )),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        // Verificar si es un producto
                        final producto = _productos.firstWhere(
                          (p) => p.id == value,
                          orElse: () => Producto(
                            id: -1,
                            nombre: '',
                            categoriaId: 0,
                            proveedorId: 0,
                            precioCompra: 0,
                            precioVenta: 0,
                          ),
                        );
                        if (producto.id != null && producto.id! > 0 && _productos.any((p) => p.id == value)) {
                          detalle.productoId = value;
                          detalle.servicioId = null;
                          detalle.paqueteId = null;
                          detalle.precioUnitario = producto.precioVenta;
                          return;
                        }
                        
                        // Verificar si es un servicio
                        final servicio = _servicios.firstWhere(
                          (s) => s.id == value,
                          orElse: () => Servicio(
                            id: -1,
                            nombre: '',
                            precio: 0,
                            duracionMinutos: 0,
                          ),
                        );
                        if (servicio.id != null && servicio.id! > 0 && _servicios.any((s) => s.id == value)) {
                          detalle.servicioId = value;
                          detalle.productoId = null;
                          detalle.paqueteId = null;
                          detalle.precioUnitario = servicio.precio;
                          return;
                        }
                        
                        // Verificar si es un paquete
                        final paquete = _paquetes.firstWhere(
                          (p) => p.id == value,
                          orElse: () => Paquete(
                            id: -1,
                            nombre: '',
                            precio: 0,
                            duracionMinutos: 0,
                          ),
                        );
                        if (paquete.id != null && paquete.id! > 0 && _paquetes.any((p) => p.id == value)) {
                          detalle.paqueteId = value;
                          detalle.productoId = null;
                          detalle.servicioId = null;
                          detalle.precioUnitario = paquete.precio;
                        }
                      });
                    },
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _eliminarDetalle(index),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: detalle.cantidad.toString(),
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Cantidad',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (value) {
                      detalle.cantidad = int.tryParse(value) ?? 1;
                      setState(() {});
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    initialValue: detalle.precioUnitario.toStringAsFixed(2),
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Precio Unitario',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (value) {
                      detalle.precioUnitario = double.tryParse(value) ?? 0.0;
                      setState(() {});
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class DetalleVentaItem {
  int? productoId;
  int? servicioId;
  int? paqueteId;
  int cantidad;
  double precioUnitario;

  DetalleVentaItem({
    this.productoId,
    this.servicioId,
    this.paqueteId,
    required this.cantidad,
    required this.precioUnitario,
  });
}

