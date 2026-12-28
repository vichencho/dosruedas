create index wksp_wsdosrm.hao_tordendetalle_torden on
    wksp_wsdosrm.hao_tordendetalle (
        ordendetalle_torden
    );


-- sqlcl_snapshot {"hash":"1cd097c7e65c3fc2dca4e6215a7efdb874572c82","type":"INDEX","name":"HAO_TORDENDETALLE_TORDEN","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>HAO_TORDENDETALLE_TORDEN</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>HAO_TORDENDETALLE</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>ORDENDETALLE_TORDEN</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}