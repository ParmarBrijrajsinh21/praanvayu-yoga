import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'config/app_config.dart';
import 'injection.dart';
import 'domain/repositories/yoga_repository.dart';
import 'presentation/bloc/catalogue_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies();
  runApp(const PraanvayuApp());
}

class PraanvayuApp extends StatelessWidget {
  const PraanvayuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CatalogueBloc(getIt<YogaRepository>())..loadClasses(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: AppConfig.appName,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        home: const CatalogueScreen(),
      ),
    );
  }
}

class CatalogueScreen extends StatelessWidget {
  const CatalogueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConfig.appName),
        actions: [
          IconButton(
            onPressed: () {
              context.read<CatalogueBloc>().loadClasses();
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: BlocBuilder<CatalogueBloc, CatalogueState>(
        builder: (context, state) {
          if (state is CatalogueLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is CatalogueLoaded) {
            return _buildClassList(state.classes);
          }

          if (state is CatalogueError) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(state.message),
                const SizedBox(height: 12),
                if (state.cachedClasses.isNotEmpty) ...[
                  const Text('Showing saved classes:'),
                  Expanded(child: _buildClassList(state.cachedClasses)),
                ],
                ElevatedButton(
                  onPressed: () {
                    context.read<CatalogueBloc>().retry();
                  },
                  child: const Text('Retry'),
                ),
                TextButton(
                  onPressed: () {
                    context.read<CatalogueBloc>().clearCache();
                  },
                  child: const Text('Clear Saved List'),
                ),
              ],
            );
          }

          return const Center(child: Text('Loading Yoga Classes...'));
        },
      ),
    );
  }

  Widget _buildClassList(List classes) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 600 ? 2 : 1;

        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            childAspectRatio: 2.5,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: classes.length,
          itemBuilder: (context, index) {
            final yogaClass = classes[index];

            return Card(
              child: ListTile(
                title: Text(yogaClass.name),
                subtitle: Text('${yogaClass.day} | ${yogaClass.time}'),
                trailing: Text('₹${yogaClass.fee}'),
              ),
            );
          },
        );
      },
    );
  }
}
