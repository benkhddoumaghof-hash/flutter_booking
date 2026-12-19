import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/resource.dart';

class ResourceCard extends StatelessWidget {
  final Resource resource;
  final VoidCallback onTap;
  const ResourceCard({super.key, required this.resource, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        onTap: onTap,
        child: Row(children: [
          SizedBox(
            width: 100,
            height: 100,
            child: resource.imageUrl.isEmpty
                ? const ColoredBox(
                    color: Colors.black12, child: Icon(Icons.meeting_room, size: 40))
                : CachedNetworkImage(imageUrl: resource.imageUrl, fit: BoxFit.cover),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(resource.name, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(resource.description, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.people, size: 16),
                  Text(' ${resource.capacity}   '),
                  Chip(
                    label: Text(resource.type),
                    visualDensity: VisualDensity.compact,
                  ),
                ]),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}