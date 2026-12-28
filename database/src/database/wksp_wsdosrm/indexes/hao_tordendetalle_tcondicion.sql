create index wksp_wsdosrm.hao_tordendetalle_tcondicion on
    wksp_wsdosrm.hao_tordendetalle (
        ordendetalle_tcondicion
    );


-- sqlcl_snapshot {"hash":"e52b4854d13d25550108efea798b84d3eb284d3e","type":"INDEX","name":"HAO_TORDENDETALLE_TCONDICION","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>HAO_TORDENDETALLE_TCONDICION</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>HAO_TORDENDETALLE</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>ORDENDETALLE_TCONDICION</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}