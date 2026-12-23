package org.example.vehicleservicetracker.util;

import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;

import java.util.Set;

public final class PageRequests {

    private PageRequests() {}

    public static PageRequest of(int page, int size, String sortBy, String direction, Set<String> allowed) {
        if (!allowed.contains(sortBy)) {
            throw new IllegalArgumentException("Cannot sort by: " + sortBy);
        }
        Sort.Direction dir = "asc".equalsIgnoreCase(direction) ? Sort.Direction.ASC : Sort.Direction.DESC;
        Sort sort = Sort.by(dir, sortBy).and(Sort.by(dir, "id"));
        return PageRequest.of(Math.max(page, 0), Math.min(Math.max(size, 1), 100), sort);
    }
}