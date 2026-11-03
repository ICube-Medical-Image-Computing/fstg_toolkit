# Copyright 2025 ICube (University of Strasbourg - CNRS)
# author: Julien PONTABRY (ICube)
#
# This software is a computer program whose purpose is to provide a toolkit
# to model, process and analyze the longitudinal reorganization of brain
# connectivity data, as functional MRI for instance.
#
# This software is governed by the CeCILL license under French law and
# abiding by the rules of distribution of free software. You can use,
# modify and/or redistribute the software under the terms of the CeCILL
# license as circulated by CEA, CNRS and INRIA at the following URL
# "http://www.cecill.info".
#
# As a counterpart to the access to the source code and rights to copy,
# modify and redistribute granted by the license, users are provided only
# with a limited warranty and the software's author, the holder of the
# economic rights, and the successive licensors have only limited
# liability.
#
# In this respect, the user's attention is drawn to the risks associated
# with loading, using, modifying and/or developing or reproducing the
# software by the user in light of its specific status of free software,
# that may mean that it is complicated to manipulate, and that also
# therefore means that it is reserved for developers and experienced
# professionals having in-depth computer knowledge. Users are therefore
# encouraged to load and test the software's suitability as regards their
# requirements in conditions enabling the security of their systems and/or
# data to be ensured and, more generally, to use and operate it in the
# same conditions as regards security.
#
# The fact that you are presently reading this means that you have had
# knowledge of the CeCILL license and that you accept its terms.

import importlib.util
import json
import pickle
import tempfile
import unittest
from pathlib import Path

batch_process_path = Path(__file__).parent.parent / 'src' / 'fstg_toolkit' / 'spminer' / 'batch_process.py'
spec = importlib.util.spec_from_file_location('batch_process', batch_process_path)
batch_process = importlib.util.module_from_spec(spec)
spec.loader.exec_module(batch_process)


class SPMinerEncodingTestCase(unittest.TestCase):
    def setUp(self):
        self.tmp_dir = tempfile.TemporaryDirectory()
        self.dir_path = Path(self.tmp_dir.name)

        self.graph1 = {
            'nodes': [{'id': 1, 'region': 'R2'}, {'id': 2, 'region': 'R1'}, {'id': 3, 'region': 'R2'}],
            'edges': [{'source': 1, 'target': 2, 'type': 'spatial'},
                      {'source': 1, 'target': 3, 'type': 'temporal', 'transition': 'EQ'}]}
        self.graph2 = {
            'nodes': [{'id': 1, 'region': 'R3'}, {'id': 2, 'region': 'R2'}, {'id': 3}],
            'edges': [{'source': 1, 'target': 2, 'type': 'spatial'},
                      {'source': 2, 'target': 3, 'type': 'temporal', 'transition': 'PO'}]}

        self.json1 = self.dir_path / 'graph1.json'
        self.json2 = self.dir_path / 'graph2.json'
        self.json1.write_text(json.dumps(self.graph1))
        self.json2.write_text(json.dumps(self.graph2))

        self.expected_encoding = {'R1': 1, 'R2': 2, 'R3': 3, 'Unknown': 4}

    def tearDown(self):
        self.tmp_dir.cleanup()

    def test_build_region_encoding(self):
        encoding = batch_process.build_region_encoding([self.json1, self.json2])
        self.assertDictEqual(encoding, self.expected_encoding)

    def test_build_region_encoding_order_independent(self):
        self.assertDictEqual(batch_process.build_region_encoding([self.json1, self.json2]),
                             batch_process.build_region_encoding([self.json2, self.json1]))

    def test_build_region_encoding_no_unknown(self):
        encoding = batch_process.build_region_encoding([self.json1])
        self.assertDictEqual(encoding, {'R1': 1, 'R2': 2})

    def __check_codes(self, preprocess, json_file, graph_data):
        encoding = batch_process.build_region_encoding([self.json1, self.json2])
        pkl_path = self.dir_path / f'{json_file.stem}.pkl'
        preprocess(json_file, pkl_path, encoding)

        with open(pkl_path, 'rb') as f:
            graph = pickle.load(f)

        codes = sorted(data['node_feature'] for _, data in graph.nodes(data=True))
        expected = sorted(encoding[node.get('region', 'Unknown')] for node in graph_data['nodes'])
        self.assertListEqual(codes, expected)

    def test_preprocess_codes(self):
        for preprocess in (batch_process.preprocess_graph_temporal,
                           batch_process.preprocess_graph_spatial,
                           batch_process.preprocess_graph_spatiotemporal):
            for json_file, graph_data in ((self.json1, self.graph1), (self.json2, self.graph2)):
                with self.subTest(preprocess=preprocess.__name__, graph=json_file.stem):
                    self.__check_codes(preprocess, json_file, graph_data)


if __name__ == '__main__':
    unittest.main()
