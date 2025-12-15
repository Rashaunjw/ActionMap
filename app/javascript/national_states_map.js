import $ from 'jquery';
import * as d3 from 'd3';
import * as topojson from 'topojson';

import mapUtils from './map_utils';

$(() => {
  function NationMap() {
    const map = Object.create(Map.prototype);
    map.width = 950;
    map.height = 600;
    map.svgElement = d3.select('#actionmap-national-view')
      .attr('width', map.width)
      .attr('height', map.height)
      .attr('preserveAspectRatio', 'xMinYMin meet');

    map.infoContainer = $('#actionmap-info-container');
    map.topojsonUrl = `${window.location.origin}${map.infoContainer.attr('data-states-topojson-file')}`;
    map.objectsKey = 'cb_2018_us_state_500k';
    return map;
  }

  const nationalMap = new NationMap();
  d3.json(nationalMap.topojsonUrl).then((topology) => { /** Topology is a topojson object */
    /** Convert topojson to geojson */
    const geojson = topojson.feature(
      topology,
      topology.objects[nationalMap.objectsKey],
    );
    const projection = d3.geoAlbersUsa()
      .fitExtent(
        [
          [20, 20], /** Padding of 20px on both x and y axis */
          [nationalMap.width, nationalMap.height],
        ],
        geojson,
      );
    const path = d3.geoPath().projection(projection);

    const clickCallback = (elem) => {
      const stateSymbol = elem.attr('data-state-symbol');
      window.location.href = `/state/${stateSymbol}`;
    };

    // Generate a unique color for each state based on its FIPS code
    const getStateColor = (fipsCode) => {
      // Use a color palette with distinct colors
      const colors = [
        '#FF6B6B', '#4ECDC4', '#45B7D1', '#FFA07A', '#98D8C8',
        '#F7DC6F', '#BB8FCE', '#85C1E2', '#F8B739', '#52BE80',
        '#EC7063', '#5DADE2', '#F4D03F', '#AF7AC5', '#48C9B0',
        '#F39C12', '#E74C3C', '#3498DB', '#2ECC71', '#9B59B6',
        '#1ABC9C', '#E67E22', '#34495E', '#16A085', '#27AE60',
        '#2980B9', '#8E44AD', '#C0392B', '#D35400', '#7F8C8D',
        '#F1C40F', '#E91E63', '#00BCD4', '#4CAF50', '#FF9800',
        '#9C27B0', '#2196F3', '#FF5722', '#009688', '#795548',
        '#607D8B', '#CDDC39', '#FFC107', '#3F51B5', '#00ACC1',
        '#8BC34A', '#FF4081', '#673AB7', '#FF9800', '#00BCD4',
        '#4CAF50', '#FF5722', '#9E9E9E', '#FFC107', '#2196F3'
      ];
      // Use FIPS code as index to get consistent color per state
      return colors[parseInt(fipsCode) % colors.length];
    };

    const paths = nationalMap.svgElement.selectAll('path')
      .data(geojson.features)
      .enter()
      .append('path')
      .attr('class', 'actionmap-view-region')
      .attr('tabindex', 0)
      .attr('role', 'link')
      .attr('aria-label', (el) => el.properties.NAME)
      .attr('data-state-name', (el) => el.properties.NAME)
      .attr('data-state-fips-code', (el) => el.properties.STATEFP)
      .attr('data-state-symbol', (el) => el.properties.STUSPS)
      .attr('data-state-color', (el) => getStateColor(el.properties.STATEFP))
      .attr('d', path)
      .attr('fill', '#e0e0e0') // Default fill color
      .attr('stroke', '#ffffff')
      .attr('stroke-width', '1px');

    // Add hover event handlers for color changes
    paths.on('mouseenter', function() {
      const color = d3.select(this).attr('data-state-color');
      d3.select(this)
        .attr('fill', color)
        .attr('stroke', '#333333')
        .attr('stroke-width', '2px');
    });

    paths.on('mouseleave', function() {
      d3.select(this)
        .attr('fill', '#e0e0e0')
        .attr('stroke', '#ffffff')
        .attr('stroke-width', '1px');
    });

    // Add focus event handlers for keyboard navigation
    paths.on('focus', function() {
      const color = d3.select(this).attr('data-state-color');
      d3.select(this)
        .attr('fill', color)
        .attr('stroke', '#333333')
        .attr('stroke-width', '2px');
    });

    paths.on('blur', function() {
      d3.select(this)
        .attr('fill', '#e0e0e0')
        .attr('stroke', '#ffffff')
        .attr('stroke-width', '1px');
    });

    const targets = $('.actionmap-view-region');
    const hoverHtmlProvider = (elem) => {
      const stateName = elem.attr('data-state-name');
      const stateSymbol = elem.attr('data-state-symbol');
      // Always show state name prominently
      return `<strong>${stateName}</strong> (${stateSymbol})`;
    };
    mapUtils.handleMapMouseEvents(targets, hoverHtmlProvider, clickCallback);
    
    // Hide info box only when mouse leaves the entire SVG map
    const svgElement = nationalMap.svgElement.node();
    $(svgElement).on('mouseleave', () => {
      const infoBox = $('#actionmap-info-box');
      infoBox.css('display', 'none');
      infoBox.css('opacity', '0');
      infoBox.css('visibility', 'hidden');
    });
  });
});
