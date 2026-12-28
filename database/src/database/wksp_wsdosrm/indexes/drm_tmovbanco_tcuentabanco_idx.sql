create index wksp_wsdosrm.drm_tmovbanco_tcuentabanco_idx on
    wksp_wsdosrm.drm_tmovbanco (
        movbanco_tcuentabanco
    );


-- sqlcl_snapshot {"hash":"cb309909a9955245f0640b64e59e1121528b13be","type":"INDEX","name":"DRM_TMOVBANCO_TCUENTABANCO_IDX","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DRM_TMOVBANCO_TCUENTABANCO_IDX</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TMOVBANCO</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>MOVBANCO_TCUENTABANCO</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}