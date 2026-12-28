create index wksp_wsdosrm.dmm_tordendetalle_tcondicion on
    wksp_wsdosrm.dmm_tordendetalle (
        ordendetalle_tcondicion
    );


-- sqlcl_snapshot {"hash":"fff366c86768fcf2e6d496765fdd4ed66cd70786","type":"INDEX","name":"DMM_TORDENDETALLE_TCONDICION","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DMM_TORDENDETALLE_TCONDICION</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DMM_TORDENDETALLE</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>ORDENDETALLE_TCONDICION</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}