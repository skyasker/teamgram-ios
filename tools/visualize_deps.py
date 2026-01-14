#!/usr/bin/env python3
"""
Bazel 依赖关系可视化工具
分析 BUILD 文件并生成依赖关系图
"""

import os
import re
import json
from pathlib import Path
from collections import defaultdict
import html

def parse_build_file(filepath):
    """解析 BUILD 文件，提取 target 名称和依赖"""
    targets = {}
    
    try:
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
    except:
        return targets
    
    # 获取包路径
    rel_path = os.path.relpath(filepath, PROJECT_ROOT)
    package_path = os.path.dirname(rel_path)
    if package_path == '.':
        package_path = ''
    
    # 匹配常见的 rule 类型
    rule_patterns = [
        r'swift_library\s*\(\s*name\s*=\s*"([^"]+)"',
        r'objc_library\s*\(\s*name\s*=\s*"([^"]+)"',
        r'ios_application\s*\(\s*name\s*=\s*"([^"]+)"',
        r'ios_framework\s*\(\s*name\s*=\s*"([^"]+)"',
        r'ios_extension\s*\(\s*name\s*=\s*"([^"]+)"',
        r'cc_library\s*\(\s*name\s*=\s*"([^"]+)"',
        r'apple_static_library\s*\(\s*name\s*=\s*"([^"]+)"',
    ]
    
    # 提取所有 target
    for pattern in rule_patterns:
        matches = re.finditer(pattern, content)
        for match in matches:
            target_name = match.group(1)
            full_label = f"//{package_path}:{target_name}" if package_path else f"//:{target_name}"
            
            # 查找该 target 的 deps
            deps = extract_deps(content, match.start(), target_name)
            targets[full_label] = {
                'name': target_name,
                'package': package_path,
                'deps': deps,
                'type': pattern.split(r'\s*')[0]
            }
    
    return targets

def extract_deps(content, start_pos, target_name):
    """从 target 定义中提取 deps"""
    deps = []
    
    # 找到该 target 的结束位置（匹配括号）
    paren_count = 0
    started = False
    end_pos = start_pos
    
    for i, char in enumerate(content[start_pos:], start_pos):
        if char == '(':
            paren_count += 1
            started = True
        elif char == ')':
            paren_count -= 1
            if started and paren_count == 0:
                end_pos = i
                break
    
    target_content = content[start_pos:end_pos]
    
    # 提取 deps 列表，改进正则以支持多行和嵌套
    # 首先找到 deps = [ 的位置
    deps_start = re.search(r'deps\s*=\s*\[', target_content, re.DOTALL)
    if deps_start:
        # 从 [ 后面开始，找到匹配的 ]
        bracket_start = deps_start.end()
        bracket_count = 1
        bracket_end = bracket_start
        
        for i in range(bracket_start, len(target_content)):
            if target_content[i] == '[':
                bracket_count += 1
            elif target_content[i] == ']':
                bracket_count -= 1
                if bracket_count == 0:
                    bracket_end = i
                    break
        
        if bracket_count == 0:
            deps_content = target_content[bracket_start:bracket_end]
            # 提取所有依赖标签（处理单引号和双引号）
            dep_labels = re.findall(r'["\']([^"\']+)["\']', deps_content)
            deps.extend(dep_labels)
    
    return deps

def normalize_label(label, current_package):
    """规范化依赖标签"""
    if label.startswith('@'):
        # 外部依赖，保持原样
        return label
    elif label.startswith('//'):
        # 绝对路径
        if ':' not in label:
            # 没有指定 target，使用包名的最后一部分作为 target
            package = label[2:]  # 去掉 //
            target_name = package.split('/')[-1]
            return f"{label}:{target_name}"
        return label
    elif label.startswith(':'):
        # 相对路径（当前包）
        return f"//{current_package}{label}"
    else:
        # 简单名称（当前包）
        return f"//{current_package}:{label}"

def generate_package_list(packages):
    """生成包列表 HTML"""
    items = []
    sorted_packages = sorted(packages.items())[:50]
    for p, v in sorted_packages:
        pkg_name = p or "root"
        items.append(f'<div class="package-item" onclick="filterPackage(\'{p}\')">{pkg_name} ({len(v)})</div>')
    result = ''.join(items)
    if len(packages) > 50:
        result += f'<div style="color:#888">...还有 {len(packages) - 50} 个包</div>'
    return result

def generate_html_visualization(all_targets, output_file):
    """生成 HTML 可视化页面"""
    
    # 构建节点和边
    nodes = []
    edges = []
    node_ids = {}
    
    # 按包分组
    packages = defaultdict(list)
    for label, info in all_targets.items():
        packages[info['package']].append(label)
    
    # 生成节点
    node_id = 0
    colors = {
        'swift_library': '#4CAF50',
        'objc_library': '#2196F3',
        'ios_application': '#FF5722',
        'ios_framework': '#9C27B0',
        'ios_extension': '#FF9800',
        'cc_library': '#795548',
        'apple_static_library': '#607D8B',
    }
    
    # 计算反向依赖（被依赖关系）
    reverse_deps = defaultdict(list)
    for label, info in all_targets.items():
        for dep in info['deps']:
            normalized_dep = normalize_label(dep, info['package'])
            if normalized_dep in all_targets:
                reverse_deps[normalized_dep].append(label)
    
    for label, info in all_targets.items():
        node_ids[label] = node_id
        color = colors.get(info['type'], '#9E9E9E')
        rdeps_count = len(reverse_deps.get(label, []))
        nodes.append({
            'id': node_id,
            'label': info['name'],
            'fullLabel': label,
            'title': f"{label}\nType: {info['type']}\nDeps: {len(info['deps'])}\nReverse Deps: {rdeps_count}",
            'group': info['package'] or 'root',
            'color': color,
            'value': len(info['deps']) + 1,
            'depsCount': len(info['deps']),
            'rdepsCount': rdeps_count,
            'targetType': info['type']
        })
        node_id += 1
    
    # 生成边（同时记录方向信息）
    edge_id = 0
    for label, info in all_targets.items():
        from_id = node_ids[label]
        for dep in info['deps']:
            # 规范化依赖
            normalized_dep = normalize_label(dep, info['package'])
            if normalized_dep in node_ids:
                edges.append({
                    'id': edge_id,
                    'from': from_id,
                    'to': node_ids[normalized_dep],
                    'arrows': 'to',
                    'edgeType': 'dep'  # 标记为依赖边
                })
                edge_id += 1
    
    # 构建反向依赖映射供前端使用
    reverse_deps_map = {}
    for label, rdeps in reverse_deps.items():
        if label in node_ids:
            reverse_deps_map[node_ids[label]] = [node_ids[r] for r in rdeps if r in node_ids]
    
    # 生成统计信息
    stats = {
        'total_targets': len(all_targets),
        'total_packages': len(packages),
        'total_edges': len(edges),
        'by_type': defaultdict(int)
    }
    for info in all_targets.values():
        stats['by_type'][info['type']] += 1
    
    # 生成 HTML
    html_content = f'''<!DOCTYPE html>
<html>
<head>
    <title>Bazel 依赖关系图 - teamgram-ios</title>
    <script type="text/javascript" src="https://unpkg.com/vis-network/standalone/umd/vis-network.min.js"></script>
    <style type="text/css">
        * {{
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }}
        body {{
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            background: #1a1a2e;
            color: #eee;
        }}
        .container {{
            display: flex;
            height: 100vh;
        }}
        #sidebar {{
            width: 300px;
            background: #16213e;
            padding: 20px;
            overflow-y: auto;
            border-right: 1px solid #0f3460;
        }}
        #mynetwork {{
            flex: 1;
            height: 100vh;
            background: #1a1a2e;
        }}
        h1 {{
            font-size: 1.5em;
            margin-bottom: 20px;
            color: #e94560;
        }}
        h2 {{
            font-size: 1.1em;
            margin: 15px 0 10px 0;
            color: #0f4c75;
            border-bottom: 1px solid #0f3460;
            padding-bottom: 5px;
        }}
        .stats {{
            background: #0f3460;
            padding: 15px;
            border-radius: 8px;
            margin-bottom: 20px;
        }}
        .stat-item {{
            display: flex;
            justify-content: space-between;
            margin: 8px 0;
        }}
        .stat-value {{
            font-weight: bold;
            color: #e94560;
        }}
        .legend {{
            margin-top: 20px;
        }}
        .legend-item {{
            display: flex;
            align-items: center;
            margin: 8px 0;
        }}
        .legend-color {{
            width: 20px;
            height: 20px;
            border-radius: 4px;
            margin-right: 10px;
        }}
        .search-box {{
            width: 100%;
            padding: 10px;
            margin-bottom: 15px;
            border: 1px solid #0f3460;
            border-radius: 5px;
            background: #1a1a2e;
            color: #eee;
        }}
        .search-box:focus {{
            outline: none;
            border-color: #e94560;
        }}
        #node-info {{
            background: #0f3460;
            padding: 15px;
            border-radius: 8px;
            margin-top: 20px;
            display: none;
        }}
        #node-info.visible {{
            display: block;
        }}
        .package-list {{
            max-height: 200px;
            overflow-y: auto;
            font-size: 0.85em;
        }}
        .package-item {{
            padding: 3px 0;
            cursor: pointer;
            transition: color 0.2s;
        }}
        .package-item:hover {{
            color: #e94560;
        }}
        .view-mode {{
            display: flex;
            gap: 10px;
            margin-bottom: 15px;
            padding: 10px;
            background: #0f3460;
            border-radius: 5px;
        }}
        .view-mode label {{
            cursor: pointer;
            display: flex;
            align-items: center;
            gap: 5px;
            font-size: 0.9em;
        }}
        .view-mode input {{
            cursor: pointer;
        }}
        .reset-btn {{
            width: 100%;
            padding: 10px;
            margin-bottom: 15px;
            background: #e94560;
            border: none;
            border-radius: 5px;
            color: white;
            font-size: 1em;
            cursor: pointer;
            transition: background 0.2s;
        }}
        .reset-btn:hover {{
            background: #ff6b6b;
        }}
        .dep-list {{
            max-height: 150px;
            overflow-y: auto;
            font-size: 0.85em;
            margin-top: 10px;
        }}
        .dep-item {{
            padding: 3px 5px;
            margin: 2px 0;
            background: #1a1a2e;
            border-radius: 3px;
            cursor: pointer;
            transition: background 0.2s;
        }}
        .dep-item:hover {{
            background: #e94560;
        }}
        .dep-section {{
            margin-top: 10px;
        }}
        .dep-section-title {{
            font-weight: bold;
            color: #4CAF50;
            margin-bottom: 5px;
        }}
        .rdep-section-title {{
            font-weight: bold;
            color: #FF9800;
            margin-bottom: 5px;
        }}
        .highlight-deps {{
            box-shadow: 0 0 10px #4CAF50;
        }}
        .highlight-rdeps {{
            box-shadow: 0 0 10px #FF9800;
        }}
    </style>
</head>
<body>
    <div class="container">
        <div id="sidebar">
            <h1>🔗 依赖关系图</h1>
            <input type="text" class="search-box" id="search" placeholder="搜索 target...">
            
            <button class="reset-btn" onclick="resetView()">🔄 重置视图</button>
            
            <div class="view-mode">
                <label><input type="radio" name="viewMode" value="all" checked onclick="setViewMode('all')"> 全部</label>
                <label><input type="radio" name="viewMode" value="deps" onclick="setViewMode('deps')"> 依赖</label>
                <label><input type="radio" name="viewMode" value="rdeps" onclick="setViewMode('rdeps')"> 被依赖</label>
            </div>
            
            <div class="stats">
                <div class="stat-item">
                    <span>总 Targets</span>
                    <span class="stat-value">{stats['total_targets']}</span>
                </div>
                <div class="stat-item">
                    <span>总 Packages</span>
                    <span class="stat-value">{stats['total_packages']}</span>
                </div>
                <div class="stat-item">
                    <span>依赖关系</span>
                    <span class="stat-value">{stats['total_edges']}</span>
                </div>
            </div>
            
            <h2>📊 按类型统计</h2>
            <div class="stats">
                {''.join(f'<div class="stat-item"><span>{t}</span><span class="stat-value">{c}</span></div>' for t, c in sorted(dict(stats['by_type']).items()))}
            </div>
            
            <h2>🎨 图例</h2>
            <div class="legend">
                <div class="legend-item"><div class="legend-color" style="background: #4CAF50"></div>swift_library</div>
                <div class="legend-item"><div class="legend-color" style="background: #2196F3"></div>objc_library</div>
                <div class="legend-item"><div class="legend-color" style="background: #FF5722"></div>ios_application</div>
                <div class="legend-item"><div class="legend-color" style="background: #9C27B0"></div>ios_framework</div>
                <div class="legend-item"><div class="legend-color" style="background: #FF9800"></div>ios_extension</div>
                <div class="legend-item"><div class="legend-color" style="background: #795548"></div>cc_library</div>
            </div>
            
            <h2>📦 Packages ({stats['total_packages']})</h2>
            <div class="package-list">
                {generate_package_list(packages)}
            </div>
            
            <div id="node-info">
                <h2>🔍 选中节点</h2>
                <div id="node-details"></div>
            </div>
        </div>
        <div id="mynetwork"></div>
    </div>
    
    <script type="text/javascript">
        var nodes = new vis.DataSet({json.dumps(nodes)});
        var edges = new vis.DataSet({json.dumps(edges)});
        var reverseDepsMap = {json.dumps(reverse_deps_map)};
        var currentViewMode = 'all';
        var selectedNodeId = null;
        
        var container = document.getElementById('mynetwork');
        var data = {{
            nodes: nodes,
            edges: edges
        }};
        
        var options = {{
            nodes: {{
                shape: 'dot',
                font: {{
                    size: 12,
                    color: '#ffffff'
                }},
                borderWidth: 2
            }},
            edges: {{
                width: 1,
                color: {{
                    color: '#444',
                    highlight: '#e94560'
                }},
                smooth: {{
                    type: 'continuous'
                }}
            }},
            physics: {{
                stabilization: {{
                    iterations: 200
                }},
                barnesHut: {{
                    gravitationalConstant: -3000,
                    springConstant: 0.001,
                    springLength: 200
                }}
            }},
            interaction: {{
                hover: true,
                tooltipDelay: 200,
                hideEdgesOnDrag: true
            }}
        }};
        
        var network = new vis.Network(container, data, options);
        
        // 搜索功能
        document.getElementById('search').addEventListener('input', function(e) {{
            var searchTerm = e.target.value.toLowerCase();
            nodes.forEach(function(node) {{
                if (node.label.toLowerCase().includes(searchTerm) || searchTerm === '') {{
                    nodes.update({{id: node.id, hidden: false}});
                }} else {{
                    nodes.update({{id: node.id, hidden: true}});
                }}
            }});
        }});
        
        // 获取节点的依赖列表
        function getNodeDeps(nodeId) {{
            var deps = [];
            edges.forEach(function(edge) {{
                if (edge.from === nodeId) {{
                    deps.push(edge.to);
                }}
            }});
            return deps;
        }}
        
        // 获取节点的被依赖列表
        function getNodeRdeps(nodeId) {{
            return reverseDepsMap[nodeId] || [];
        }}
        
        // 生成依赖列表HTML
        function generateDepListHtml(depIds, title, cssClass) {{
            if (depIds.length === 0) return '';
            var html = '<div class="dep-section"><div class="' + cssClass + '">' + title + ' (' + depIds.length + ')</div><div class="dep-list">';
            depIds.forEach(function(id) {{
                var depNode = nodes.get(id);
                if (depNode) {{
                    html += '<div class="dep-item" onclick="focusNode(' + id + ')">' + depNode.label + '</div>';
                }}
            }});
            html += '</div></div>';
            return html;
        }}
        
        // 聚焦到某个节点
        function focusNode(nodeId) {{
            network.focus(nodeId, {{
                scale: 1.5,
                animation: {{
                    duration: 500,
                    easingFunction: 'easeInOutQuad'
                }}
            }});
            network.selectNodes([nodeId]);
            showNodeDetails(nodeId);
        }}
        
        // 显示节点详情
        function showNodeDetails(nodeId) {{
            selectedNodeId = nodeId;
            var node = nodes.get(nodeId);
            var deps = getNodeDeps(nodeId);
            var rdeps = getNodeRdeps(nodeId);
            
            document.getElementById('node-info').classList.add('visible');
            var html = 
                '<p><strong>Name:</strong> ' + node.label + '</p>' +
                '<p><strong>Label:</strong> <span style="font-size:0.8em;color:#888">' + node.fullLabel + '</span></p>' +
                '<p><strong>Package:</strong> ' + node.group + '</p>' +
                '<p><strong>Type:</strong> ' + node.targetType + '</p>' +
                '<p><strong>依赖数:</strong> <span style="color:#4CAF50">' + deps.length + '</span></p>' +
                '<p><strong>被依赖数:</strong> <span style="color:#FF9800">' + rdeps.length + '</span></p>';
            
            html += generateDepListHtml(deps, '📦 依赖', 'dep-section-title');
            html += generateDepListHtml(rdeps, '🔙 被依赖', 'rdep-section-title');
            
            document.getElementById('node-details').innerHTML = html;
        }}
        
        // 点击节点显示详情并只显示相关节点
        network.on('click', function(params) {{
            if (params.nodes.length > 0) {{
                var nodeId = params.nodes[0];
                showNodeDetails(nodeId);
                filterToRelatedNodes(nodeId);
            }}
        }});
        
        // 只显示选中节点及其依赖/被依赖节点
        function filterToRelatedNodes(nodeId) {{
            selectedNodeId = nodeId;
            var deps = getNodeDeps(nodeId);
            var rdeps = getNodeRdeps(nodeId);
            
            // 合并所有相关节点
            var relatedNodes = [nodeId].concat(deps).concat(rdeps);
            
            // 隐藏不相关的节点
            nodes.forEach(function(node) {{
                if (relatedNodes.indexOf(node.id) !== -1) {{
                    nodes.update({{id: node.id, hidden: false}});
                }} else {{
                    nodes.update({{id: node.id, hidden: true}});
                }}
            }});
            
            // 聚焦到选中节点
            setTimeout(function() {{
                network.fit({{
                    nodes: relatedNodes,
                    animation: {{
                        duration: 500,
                        easingFunction: 'easeInOutQuad'
                    }}
                }});
            }}, 100);
        }}
        
        // 重置视图显示所有节点
        function resetView() {{
            selectedNodeId = null;
            currentViewMode = 'all';
            document.querySelector('input[name="viewMode"][value="all"]').checked = true;
            document.getElementById('node-info').classList.remove('visible');
            document.getElementById('search').value = '';
            
            // 显示所有节点
            nodes.forEach(function(node) {{
                nodes.update({{id: node.id, hidden: false}});
            }});
            
            // 重新适应视图
            network.fit({{
                animation: {{
                    duration: 500,
                    easingFunction: 'easeInOutQuad'
                }}
            }});
        }}
        
        // 按包过滤
        function filterPackage(pkg) {{
            nodes.forEach(function(node) {{
                if (node.group === pkg || pkg === '') {{
                    nodes.update({{id: node.id, hidden: false}});
                }} else {{
                    nodes.update({{id: node.id, hidden: true}});
                }}
            }});
        }}
        
        // 设置视图模式
        function setViewMode(mode) {{
            currentViewMode = mode;
            if (selectedNodeId !== null) {{
                if (mode === 'all') {{
                    filterToRelatedNodes(selectedNodeId);
                }} else {{
                    highlightConnections(selectedNodeId, mode);
                }}
            }}
        }}
        
        // 高亮显示连接（只显示依赖或被依赖）
        function highlightConnections(nodeId, mode) {{
            var deps = getNodeDeps(nodeId);
            var rdeps = getNodeRdeps(nodeId);
            
            var visibleNodes = [nodeId];
            if (mode === 'deps') {{
                visibleNodes = visibleNodes.concat(deps);
            }} else if (mode === 'rdeps') {{
                visibleNodes = visibleNodes.concat(rdeps);
            }} else {{
                visibleNodes = visibleNodes.concat(deps).concat(rdeps);
            }}
            
            // 隐藏不相关的节点
            nodes.forEach(function(node) {{
                if (visibleNodes.indexOf(node.id) !== -1) {{
                    nodes.update({{id: node.id, hidden: false}});
                }} else {{
                    nodes.update({{id: node.id, hidden: true}});
                }}
            }});
            
            // 适应视图
            setTimeout(function() {{
                network.fit({{
                    nodes: visibleNodes,
                    animation: {{
                        duration: 500,
                        easingFunction: 'easeInOutQuad'
                    }}
                }});
            }}, 100);
        }}
        
        // 双击节点切换视图
        network.on('doubleClick', function(params) {{
            if (params.nodes.length > 0) {{
                var nodeId = params.nodes[0];
                selectedNodeId = nodeId;
                // 循环切换模式: all -> deps -> rdeps -> all
                if (currentViewMode === 'all') {{
                    currentViewMode = 'deps';
                }} else if (currentViewMode === 'deps') {{
                    currentViewMode = 'rdeps';
                }} else {{
                    currentViewMode = 'all';
                }}
                document.querySelector('input[name="viewMode"][value="' + currentViewMode + '"]').checked = true;
                highlightConnections(nodeId, currentViewMode);
            }}
        }});
    </script>
</body>
</html>'''
    
    with open(output_file, 'w', encoding='utf-8') as f:
        f.write(html_content)
    
    print(f"✅ HTML 可视化已生成: {output_file}")
    return stats

def main():
    global PROJECT_ROOT
    PROJECT_ROOT = Path(__file__).parent.parent
    
    print("🔍 扫描 BUILD 文件...")
    
    all_targets = {}
    build_files = list(PROJECT_ROOT.rglob('BUILD'))
    
    # 过滤掉 bazel-* 目录和 third-party 目录
    build_files = [f for f in build_files if not any(p.startswith('bazel-') or p == 'third-party' for p in f.parts)]
    
    print(f"📁 找到 {len(build_files)} 个 BUILD 文件")
    
    for build_file in build_files:
        targets = parse_build_file(build_file)
        all_targets.update(targets)
    
    print(f"🎯 解析到 {len(all_targets)} 个 targets")
    
    # 生成 HTML 可视化
    output_file = PROJECT_ROOT / 'tools' / 'deps_visualization.html'
    stats = generate_html_visualization(all_targets, output_file)
    
    print(f"\n📊 统计信息:")
    print(f"   - 总 Targets: {stats['total_targets']}")
    print(f"   - 总 Packages: {stats['total_packages']}")
    print(f"   - 依赖关系: {stats['total_edges']}")
    print(f"\n🌐 在浏览器中打开: {output_file}")

if __name__ == '__main__':
    main()
